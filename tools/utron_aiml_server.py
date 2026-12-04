"""
UTron AIML In-Game Conversational Server (development prototype).

Keyword-routed canned persona dialogue for UTronAIMLBridge experiments in
UT99 and UT2004. There is no machine-learning model behind it.

Listens on: http://127.0.0.1:8088 (REST) and TCP socket port 8089.
Bounded request sizes, per-connection timeouts, no wildcard CORS.
"""

import argparse
import json
import logging
import re
import socket
import threading
import zlib
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

logging.basicConfig(level=logging.INFO, format="[%(asctime)s] [%(levelname)s] [UTronAI] %(message)s")
logger = logging.getLogger("UTronAIMLServer")

HOST = "127.0.0.1"
HTTP_PORT = 8088
TCP_PORT = 8089
MAX_BODY_BYTES = 4096
MAX_TCP_BYTES = 1024
MAX_MESSAGE_CHARS = 512
SOCKET_TIMEOUT_SECONDS = 5.0

# Cybernetic Persona Knowledge Base
PERSONAS = {
    "BIT": {
        "name": "Bit",
        "description": "Binary icosahedron companion entity.",
        "responses": {
            "affirmative": "YES! YES! YES!",
            "negative": "NO! NO! NO!",
            "default": "Bit pulses in rapid binary oscillations. [YES!]"
        }
    },
    "TRON": {
        "name": "Tron",
        "description": "Legendary security program who fights for the Users.",
        "quotes": [
            "I fight for the Users. The MCP's tyranny will end on the Game Grid.",
            "Guard your identity disc. Everything you are is encoded in that ring.",
            "The I/O Tower is our only link to the Users. Keep the frequency open.",
            "Trust your reflexes, program. The Grid yields to focus, not hesitation."
        ]
    },
    "FLYNN": {
        "name": "Flynn",
        "description": "User architect and hacker who penetrated the system.",
        "quotes": [
            "Greetings, program! Just looking for proof in the Master Control Program.",
            "It's all in the wrist! Wait for the wall bounce and lead your target.",
            "On the other side, we call this coding. Down here, it's survival.",
            "Nice moves on the Grid. You handle that cycle like a seasoned hacker."
        ]
    },
    "SOLA": {
        "name": "Sola",
        "description": "Sector 7 Jai-Lai champion and high-speed courier.",
        "quotes": [
            "Meet me at the parabolic wall on the Jai-Lai court! Let's see your bank shot.",
            "A 30-meter volley is all about the spin vector. Snap your cesta arm launcher!",
            "Living Grid tiles shift beneath your feet—keep moving or enter spinout.",
            "Every bounce adds 15% kinetic charge. The longer the volley, the deadlier the strike."
        ]
    },
    "SARK": {
        "name": "Commander Sark",
        "description": "Ruthless MCP military garrison commander.",
        "quotes": [
            "You are scheduled for the Game Grid! You will fight until derez!",
            "No program defies the Master Control Program and survives!",
            "Send out the heavy tanks and Recognizers! Derez the intruder!",
            "Your User cannot protect you in my colosseum!"
        ]
    },
    "MCP": {
        "name": "Master Control Program",
        "description": "Rogue artificial intelligence controlling the system.",
        "quotes": [
            "I'm 2,415 times smarter than a human brain. You cannot win.",
            "I have already penetrated the Pentagon. Your world is next.",
            "End of line.",
            "Your functions have been terminated."
        ]
    }
}


def _tokens(message: str) -> list:
    return re.findall(r"[A-Z0-9]+", message.upper())


def _has_any(tokens: list, keywords) -> bool:
    """Whole-word / whole-phrase match, so 'THIS' never matches 'IS'."""
    joined = f" {' '.join(tokens)} "
    return any(f" {kw} " in joined for kw in keywords)


def _pick(quotes: list, msg: str) -> str:
    # crc32 is stable across processes, unlike hash() under PYTHONHASHSEED.
    return quotes[zlib.crc32(msg.encode("utf-8")) % len(quotes)]


def generate_reply(message: str, sender: str = "Player") -> dict:
    """Generates a keyword-routed persona response."""
    message = str(message)[:MAX_MESSAGE_CHARS]
    sender = str(sender)[:64] or "Player"
    tokens = _tokens(message)
    msg = " ".join(tokens)

    if _has_any(tokens, ["BIT"]):
        persona = "BIT"
        if _has_any(tokens, ["SURRENDER", "LOSE", "DIE", "DEREZ"]):
            text = PERSONAS["BIT"]["responses"]["negative"]
        elif _has_any(tokens, ["ARE", "CAN", "SHOULD", "WILL", "IS"]):
            text = PERSONAS["BIT"]["responses"]["affirmative"]
        else:
            text = PERSONAS["BIT"]["responses"]["default"]

    elif _has_any(tokens, ["SARK", "COMMANDER"]):
        persona = "SARK"
        text = _pick(PERSONAS["SARK"]["quotes"], msg)

    elif _has_any(tokens, ["MCP", "MASTER CONTROL", "END OF LINE"]):
        persona = "MCP"
        text = _pick(PERSONAS["MCP"]["quotes"], msg)

    elif _has_any(tokens, ["JAI", "LAI", "CESTA", "SOLA"]):
        persona = "SOLA"
        text = _pick(PERSONAS["SOLA"]["quotes"], msg)

    elif _has_any(tokens, ["FLYNN", "USER", "USERS", "HACK", "HACKER"]):
        persona = "FLYNN"
        text = _pick(PERSONAS["FLYNN"]["quotes"], msg)

    elif _has_any(tokens, ["TRON", "DISC", "GRID", "FIGHT", "FIGHTS"]):
        persona = "TRON"
        text = _pick(PERSONAS["TRON"]["quotes"], msg)

    elif _has_any(tokens, ["CYCLE", "CYCLES", "BIKE", "BIKES"]):
        persona = "TRON"
        text = "Maintain forward velocity. 90-degree orthogonal turns only. Let your trail do the talking."

    elif _has_any(tokens, ["HUB", "HUBS", "PORT", "GATEWAY"]):
        persona = "FLYNN"
        text = "The Central I/O Port is online. Step onto the platform to jump to active match servers."

    elif _has_any(tokens, ["HELP", "COMMANDS"]):
        persona = "BIT"
        text = "Ask about: TRON, FLYNN, SOLA, SARK, MCP, BIT, JAI-LAI, LIGHT CYCLES, or I/O HUBS. [YES!]"

    else:
        persona = "TRON"
        text = f"Program {sender}, the Digital Frontier acknowledges your signal: '{message}'. Stand by for grid instructions."

    return {
        "sender": sender,
        "persona": PERSONAS[persona]["name"],
        "reply": text,
        "status": "OK"
    }


class UTronHTTPHandler(BaseHTTPRequestHandler):
    """Handles REST HTTP queries from UT99 / UT2004 engine bridges."""

    timeout = SOCKET_TIMEOUT_SECONDS

    def _send_json(self, status: int, payload: dict) -> None:
        body = json.dumps(payload).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/health":
            host, http_port = self.server.server_address[:2]
            self._send_json(200, {
                "status": "ONLINE",
                "service": "UTron AIML In-Game Server (prototype)",
                "version": "1.1.0-Alpha.2",
                "personas": list(PERSONAS.keys()),
                "http_port": http_port,
                "tcp_port": getattr(self.server, "tcp_port", TCP_PORT),
            })
        else:
            self._send_json(404, {"status": "NOT_FOUND"})

    def do_POST(self):
        if self.path != "/chat":
            self._send_json(404, {"status": "NOT_FOUND"})
            return
        try:
            content_length = int(self.headers.get("Content-Length", ""))
        except ValueError:
            self._send_json(411, {"status": "LENGTH_REQUIRED"})
            return
        if content_length < 0 or content_length > MAX_BODY_BYTES:
            self._send_json(413, {"status": "PAYLOAD_TOO_LARGE", "max_bytes": MAX_BODY_BYTES})
            return

        body = self.rfile.read(content_length).decode("utf-8", errors="replace")
        try:
            data = json.loads(body)
        except ValueError:
            data = {"message": body, "sender": "Player"}
        if not isinstance(data, dict):
            data = {"message": str(data), "sender": "Player"}

        reply_data = generate_reply(data.get("message", ""), data.get("sender", "Player"))
        self._send_json(200, reply_data)

    def log_message(self, format, *args):
        logger.info(f"{self.client_address[0]} - {format % args}")


def _handle_tcp_client(client: socket.socket) -> None:
    with client:
        client.settimeout(SOCKET_TIMEOUT_SECONDS)
        data = client.recv(MAX_TCP_BYTES).decode("utf-8", errors="ignore").strip()
        if data:
            res = generate_reply(data)
            client.sendall(f"[{res['persona']}] {res['reply']}\n".encode("utf-8"))


def make_tcp_socket(host: str = HOST, port: int = TCP_PORT) -> socket.socket:
    server_sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server_sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server_sock.bind((host, port))
    server_sock.listen(5)
    return server_sock


def run_tcp_server(server_sock: socket.socket, stop_event: threading.Event = None) -> None:
    """Accept loop for raw text clients; a bad client never stops the loop."""
    stop_event = stop_event or threading.Event()
    server_sock.settimeout(0.5)
    host, port = server_sock.getsockname()[:2]
    logger.info(f"UTron TCP Socket Listener active on {host}:{port}")
    while not stop_event.is_set():
        try:
            client, _addr = server_sock.accept()
        except socket.timeout:
            continue
        except OSError:
            if stop_event.is_set():
                break
            logger.exception("TCP accept failed")
            continue
        try:
            _handle_tcp_client(client)
        except Exception as e:
            logger.error(f"TCP client error: {e}")


def make_http_server(host: str = HOST, port: int = HTTP_PORT, tcp_port: int = TCP_PORT) -> ThreadingHTTPServer:
    httpd = ThreadingHTTPServer((host, port), UTronHTTPHandler)
    httpd.daemon_threads = True
    httpd.tcp_port = tcp_port
    return httpd


def main(argv=None):
    parser = argparse.ArgumentParser(description="UTron AIML in-game dialogue server (localhost only).")
    parser.add_argument("--http-port", type=int, default=HTTP_PORT)
    parser.add_argument("--tcp-port", type=int, default=TCP_PORT)
    args = parser.parse_args(argv)

    logger.info("UTron AIML In-Game Server (keyword prototype)")

    tcp_sock = make_tcp_socket(HOST, args.tcp_port)
    stop_event = threading.Event()
    tcp_thread = threading.Thread(target=run_tcp_server, args=(tcp_sock, stop_event), daemon=True)
    tcp_thread.start()

    httpd = make_http_server(HOST, args.http_port, args.tcp_port)
    logger.info(f"UTron HTTP REST Daemon active on http://{HOST}:{args.http_port}")
    logger.info(f"Health check available at http://{HOST}:{args.http_port}/health")

    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        logger.info("Shutting down UTron AI Server.")
    finally:
        stop_event.set()
        tcp_sock.close()
        httpd.server_close()


if __name__ == "__main__":
    main()
