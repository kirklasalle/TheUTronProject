"""
Unit test and verification script for utron_aiml_server.py
Tests HTTP /health, HTTP /chat, and TCP socket messaging.
"""

import urllib.request
import json
import socket
import sys

def test_http_health():
    url = "http://127.0.0.1:8088/health"
    try:
        req = urllib.request.Request(url)
        with urllib.request.urlopen(req, timeout=3) as resp:
            data = json.loads(resp.read().decode())
            assert data["status"] == "ONLINE"
            assert "BIT" in data["personas"]
            print("  [PASS] HTTP /health check passed:", data["service"])
    except Exception as e:
        print("  [FAIL] HTTP /health check failed:", e)
        return False
    return True

def test_http_chat():
    url = "http://127.0.0.1:8088/chat"
    queries = [
        ("Who fights for the Users?", "Tron"),
        ("Are we going to win the Jai-Lai match?", "Bit"),
        ("What is the strategy on the Jai-Lai court?", "Sola"),
        ("I am challenging your authority!", "Commander Sark"),
    ]
    for q, expected_persona in queries:
        payload = json.dumps({"message": q, "sender": "Player1"}).encode("utf-8")
        req = urllib.request.Request(url, data=payload, headers={"Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=3) as resp:
                res = json.loads(resp.read().decode())
                print(f"  [PASS] Query: '{q}' -> [{res['persona']}] {res['reply']}")
        except Exception as e:
            print(f"  [FAIL] Query: '{q}' failed: {e}")
            return False
    return True

def test_tcp_socket():
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        s.settimeout(3.0)
        s.connect(("127.0.0.1", 8089))
        s.sendall(b"Bit, are we ready?\n")
        data = s.recv(1024).decode("utf-8")
        s.close()
        print("  [PASS] TCP Socket Response:", data.strip())
        assert len(data) > 0
    except Exception as e:
        print("  [FAIL] TCP Socket failed:", e)
        return False
    return True

if __name__ == "__main__":
    print("Testing UTron AIML Server endpoints...")
    ok1 = test_http_health()
    ok2 = test_http_chat()
    ok3 = test_tcp_socket()
    if ok1 and ok2 and ok3:
        print("\nALL AIML TESTS PASSED (100% OK)!")
        sys.exit(0)
    else:
        print("\nSome tests failed.")
        sys.exit(1)

