"""
UTron AIML & Neural In-Game Conversational Server (Phase 4 & 5)
Provides real-time natural language dialogue and cyber persona responses
for in-engine bots and programs in UT99 GOTY and UT2004 via UTronAIMLBridge.

Listens on: http://127.0.0.1:8088 (REST) and TCP socket port 8089.
"""

import sys
import os
import json
import logging
import threading
from http.server import HTTPServer, BaseHTTPRequestHandler
import socket

logging.basicConfig(level=logging.INFO, format="[%(asctime)s] [%(levelname)s] [UTronAI] %(message)s")
logger = logging.getLogger("UTronAIMLServer")

HOST = "127.0.0.1"
HTTP_PORT = 8088
TCP_PORT = 8089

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


def generate_reply(message: str, sender: str = "Player") -> dict:
    """Generates context-aware cybernetic dialogue response."""
    msg = message.upper().strip()

    # Persona Selection & Keyword Routing
    if "BIT" in msg:
        persona = "BIT"
        if any(w in msg for w in ["ARE YOU", "CAN", "SHOULD", "WILL", "IS"]):
            text = PERSONAS["BIT"]["responses"]["affirmative"]
        elif any(w in msg for w in ["SURRENDER", "LOSE", "DIE", "DEREZ"]):
            text = PERSONAS["BIT"]["responses"]["negative"]
        else:
            text = PERSONAS["BIT"]["responses"]["default"]

    elif "SARK" in msg or "COMMANDER" in msg:
        persona = "SARK"
        quotes = PERSONAS["SARK"]["quotes"]
        text = quotes[hash(msg) % len(quotes)]

    elif "MCP" in msg or "MASTER CONTROL" in msg or "END OF LINE" in msg:
        persona = "MCP"
        quotes = PERSONAS["MCP"]["quotes"]
        text = quotes[hash(msg) % len(quotes)]

    elif "JAI" in msg or "LAI" in msg or "CESTA" in msg or "SOLA" in msg:
        persona = "SOLA"
        quotes = PERSONAS["SOLA"]["quotes"]
        text = quotes[hash(msg) % len(quotes)]

    elif "FLYNN" in msg or "USER" in msg or "HACK" in msg:
        persona = "FLYNN"
        quotes = PERSONAS["FLYNN"]["quotes"]
        text = quotes[hash(msg) % len(quotes)]

    elif "TRON" in msg or "DISC" in msg or "GRID" in msg or "FIGHT" in msg:
        persona = "TRON"
        quotes = PERSONAS["TRON"]["quotes"]
        text = quotes[hash(msg) % len(quotes)]

    elif "CYCLE" in msg or "BIKE" in msg:
        persona = "TRON"
        text = "Maintain forward velocity. 90-degree orthogonal turns only. Let your trail do the talking."

    elif "HUB" in msg or "PORT" in msg or "GATEWAY" in msg:
        persona = "FLYNN"
        text = "The Central I/O Port is online. Step onto the platform to jump to active match servers."

    elif "HELP" in msg or "COMMANDS" in msg:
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

    def do_GET(self):
        if self.path == "/health":
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Access-Control-Allow-Origin", "*")
            self.end_headers()
            payload = {
                "status": "ONLINE",
                "service": "UTron AIML & Neural In-Game Server",
                "version": "1.1.0-Alpha.1",
                "personas": list(PERSONAS.keys()),
                "http_port": HTTP_PORT,
                "tcp_port": TCP_PORT
            }
            self.wfile.write(json.dumps(payload, indent=2).encode("utf-8"))
        else:
            self.send_response(404)
            self.end_headers()

    def do_POST(self):
        if self.path == "/chat":
            content_length = int(self.headers.get("Content-Length", 0))
            body = self.rfile.read(content_length).decode("utf-8")
            try:
                data = json.loads(body)
            except Exception:
                data = {"message": body, "sender": "Player"}

            msg = data.get("message", "")
            sender = data.get("sender", "Player")
            reply_data = generate_reply(msg, sender)

            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Access-Control-Allow-Origin", "*")
            self.end_headers()
            self.wfile.write(json.dumps(reply_data).encode("utf-8"))
        else:
            self.send_response(404)
            self.end_headers()

    def log_message(self, format, *args):
        logger.info(f"{self.client_address[0]} - {format % args}")


def run_tcp_server():
    """Runs lightweight TCP socket listener for raw text clients."""
    server_sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server_sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server_sock.bind((HOST, TCP_PORT))
    server_sock.listen(5)
    logger.info(f"UTron TCP Socket Listener active on {HOST}:{TCP_PORT}")

    while True:
        try:
            client, addr = server_sock.accept()
            data = client.recv(1024).decode("utf-8", errors="ignore").strip()
            if data:
                res = generate_reply(data)
                out = f"[{res['persona']}] {res['reply']}\n"
                client.sendall(out.encode("utf-8"))
            client.close()
        except Exception as e:
            logger.error(f"TCP error: {e}")
            break


def main():
    logger.info("=========================================================")
    logger.info("  UTron AIML & Neural In-Game Server")
    logger.info("  Supporting UT99 GOTY & UT2004 Engine Sockets")
    logger.info("=========================================================")

    # Start TCP Thread
    tcp_thread = threading.Thread(target=run_tcp_server, daemon=True)
    tcp_thread.start()

    # Start HTTP Server
    httpd = HTTPServer((HOST, HTTP_PORT), UTronHTTPHandler)
    logger.info(f"UTron HTTP REST Daemon active on http://{HOST}:{HTTP_PORT}")
    logger.info(f"Health check available at http://{HOST}:{HTTP_PORT}/health")

    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        logger.info("Shutting down UTron AI Server.")
        httpd.server_close()


if __name__ == "__main__":
    main()

