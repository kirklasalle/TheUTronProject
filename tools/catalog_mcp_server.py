"""Optional read-only stdio MCP adapter for the local UTron catalogue."""

from __future__ import annotations

import argparse
import json
from pathlib import Path
import sqlite3

from mcp.server.fastmcp import FastMCP

from catalog_resources import DEFAULT_ROOT, duplicates, search


def readonly(database: Path) -> sqlite3.Connection:
    if not database.is_file():
        raise ValueError("Catalogue does not exist; run catalog_resources.py refresh first")
    connection = sqlite3.connect(database.absolute().as_uri() + "?mode=ro", uri=True)
    connection.row_factory = sqlite3.Row
    connection.execute("PRAGMA query_only=ON")
    if connection.execute("PRAGMA user_version").fetchone()[0] != 1:
        connection.close()
        raise ValueError("Unsupported catalogue schema; expected version 1")
    return connection


def create_server(database: Path) -> FastMCP:
    server = FastMCP(
        "utron-local-catalogue",
        instructions="Read-only local filesystem catalogue. No network uploads or gameplay verification.",
    )

    @server.tool()
    def catalogue_status() -> dict:
        """Return the last persisted refresh report, including exclusions/errors."""
        connection = readonly(database)
        try:
            row = connection.execute("SELECT report FROM runs ORDER BY id DESC LIMIT 1").fetchone()
            return json.loads(row[0]) if row else {"error": "No refresh recorded"}
        finally:
            connection.close()

    @server.tool()
    def catalogue_search(query: str, limit: int = 25) -> list[dict]:
        """Search local names, paths, hashes and UE1/UC symbols; does not refresh."""
        if not 1 <= limit <= 100:
            raise ValueError("limit must be between 1 and 100")
        connection = readonly(database)
        try:
            return search(connection, query, limit)
        finally:
            connection.close()

    @server.tool()
    def catalogue_duplicates(limit: int = 25) -> list[dict]:
        """List local SHA-256 duplicate groups; no copying/deleting assets."""
        if not 1 <= limit <= 100:
            raise ValueError("limit must be between 1 and 100")
        connection = readonly(database)
        try:
            return duplicates(connection, limit)
        finally:
            connection.close()

    return server


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--database", type=Path,
        default=DEFAULT_ROOT / ".mcp" / ".cache" / "utron-catalog" / "catalog.sqlite3",
    )
    args = parser.parse_args()
    create_server(args.database).run(transport="stdio")


if __name__ == "__main__":
    main()
