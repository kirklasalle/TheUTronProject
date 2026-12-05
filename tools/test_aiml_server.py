"""Tests for utron_aiml_server.py: routing plus live HTTP and TCP transport."""

import json
import socket
import threading
import urllib.error
import urllib.request

import pytest

import utron_aiml_server as server


@pytest.fixture(scope="module")
def live_server():
    tcp_sock = server.make_tcp_socket("127.0.0.1", 0)
    tcp_port = tcp_sock.getsockname()[1]
    stop_event = threading.Event()
    tcp_thread = threading.Thread(target=server.run_tcp_server, args=(tcp_sock, stop_event), daemon=True)
    tcp_thread.start()

    httpd = server.make_http_server("127.0.0.1", 0, tcp_port)
    http_thread = threading.Thread(target=httpd.serve_forever, daemon=True)
    http_thread.start()
    try:
        yield f"http://127.0.0.1:{httpd.server_address[1]}", tcp_port
    finally:
        httpd.shutdown()
        httpd.server_close()
        stop_event.set()
        tcp_sock.close()
        tcp_thread.join(timeout=2)


_NO_PROXY_OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}))


def _post(url, body, headers=None):
    req = urllib.request.Request(url, data=body, headers=headers or {"Content-Type": "application/json"})
    with _NO_PROXY_OPENER.open(req, timeout=3) as resp:
        return resp.status, json.loads(resp.read().decode()), resp.headers


@pytest.mark.parametrize("query, expected_persona", [
    ("Who fights for the Users?", "Flynn"),
    ("Bit, are we going to win?", "Bit"),
    ("What is the strategy on the Jai-Lai court?", "Sola"),
    ("I challenge you, Commander!", "Commander Sark"),
    ("End of line.", "Master Control Program"),
    ("Guard your disc on the grid", "Tron"),
])
def test_persona_routing(query, expected_persona):
    assert server.generate_reply(query)["persona"] == expected_persona


def test_keywords_match_whole_words_only():
    # "ORBIT" must not route to Bit; "THIS" must not trigger the IS affirmative.
    assert server.generate_reply("Report orbit status")["persona"] != "Bit"
    assert server.generate_reply("bit this")["reply"] == server.PERSONAS["BIT"]["responses"]["default"]


def test_quote_selection_is_deterministic():
    msg = "Tell me about the grid"
    expected = server._pick(server.PERSONAS["TRON"]["quotes"], "TELL ME ABOUT THE GRID")
    assert server.generate_reply(msg)["reply"] == expected


def test_http_health(live_server):
    base, tcp_port = live_server
    with _NO_PROXY_OPENER.open(f"{base}/health", timeout=3) as resp:
        data = json.loads(resp.read().decode())
        assert resp.headers.get("Access-Control-Allow-Origin") is None
    assert data["status"] == "ONLINE"
    assert "BIT" in data["personas"]
    assert data["tcp_port"] == tcp_port


def test_http_chat(live_server):
    base, _ = live_server
    status, res, headers = _post(f"{base}/chat", json.dumps({"message": "Bit, are we ready?", "sender": "P1"}).encode())
    assert status == 200
    assert res == {"sender": "P1", "persona": "Bit", "reply": "YES! YES! YES!", "status": "OK"}
    assert headers.get("Access-Control-Allow-Origin") is None


def test_http_chat_rejects_oversized_body(live_server):
    base, _ = live_server
    with pytest.raises(urllib.error.HTTPError) as exc:
        _post(f"{base}/chat", b"x" * (server.MAX_BODY_BYTES + 1))
    assert exc.value.code == 413


def test_http_chat_rejects_negative_length(live_server):
    base, _ = live_server
    host, port = base.removeprefix("http://").split(":")
    with socket.create_connection((host, int(port)), timeout=3) as s:
        s.sendall(b"POST /chat HTTP/1.1\r\nHost: x\r\nContent-Length: -1\r\nConnection: close\r\n\r\n")
        assert s.recv(64).startswith(b"HTTP/1.0 413")


def test_tcp_socket(live_server):
    _, tcp_port = live_server
    with socket.create_connection(("127.0.0.1", tcp_port), timeout=3) as s:
        s.sendall(b"Bit, are we ready?\n")
        assert s.recv(1024).decode("utf-8") == "[Bit] YES! YES! YES!\n"


def test_tcp_survives_silent_client(live_server):
    _, tcp_port = live_server
    # A client that disconnects without sending must not kill the accept loop.
    socket.create_connection(("127.0.0.1", tcp_port), timeout=3).close()
    with socket.create_connection(("127.0.0.1", tcp_port), timeout=3) as s:
        s.sendall(b"help\n")
        assert s.recv(1024).decode("utf-8").startswith("[Bit] Ask about:")
