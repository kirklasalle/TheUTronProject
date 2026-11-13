"""Optional adapter tests; run with the documented local dependency PYTHONPATH."""

import asyncio
import json
import os
from pathlib import Path
import sqlite3
import sys
import unittest

try:
    from mcp import ClientSession, StdioServerParameters
    from mcp.client.stdio import stdio_client
    from catalog_mcp_server import readonly
except ImportError:
    ClientSession = None


ROOT = Path(__file__).absolute().parents[1]
BASE = ROOT / ".mcp" / ".cache" / "utron-catalog"


@unittest.skipIf(ClientSession is None, "Optional MCP dependency not on PYTHONPATH")
class AdapterTests(unittest.TestCase):
    def test_readonly_database_rejects_writes(self):
        connection = readonly(BASE / "catalog.sqlite3")
        try:
            with self.assertRaises(sqlite3.OperationalError):
                connection.execute("DELETE FROM files")
            self.assertEqual(connection.execute("PRAGMA query_only").fetchone()[0], 1)
        finally:
            connection.close()

    def test_missing_database_does_not_create_it(self):
        missing = BASE / "nonexistent-mcp-test.sqlite3"
        with self.assertRaises(ValueError):
            readonly(missing)
        self.assertFalse(missing.exists())

    def test_real_stdio_protocol(self):
        async def exercise():
            database = BASE / "catalog.sqlite3"
            before = database.stat()
            params = StdioServerParameters(
                command=sys.executable,
                args=[str(ROOT / "tools" / "catalog_mcp_server.py")],
                env={**os.environ, "PYTHONPATH": str(BASE / "python-deps")},
                cwd=str(ROOT),
            )
            evidence = {}
            async with stdio_client(params) as (read, write):
                async with ClientSession(read, write) as client:
                    init = await client.initialize()
                    evidence["initialize"] = init.model_dump(mode="json")
                    listing = await client.list_tools()
                    evidence["tools"] = listing.model_dump(mode="json")
                    names = {tool.name for tool in listing.tools}
                    self.assertEqual(names, {
                        "catalogue_status", "catalogue_search", "catalogue_duplicates",
                    })
                    for name, arguments in (
                        ("catalogue_status", {}),
                        ("catalogue_search", {"query": "baton", "limit": 3}),
                        ("catalogue_duplicates", {"limit": 1}),
                    ):
                        result = await client.call_tool(name, arguments)
                        self.assertFalse(result.isError, result)
                        evidence[name] = result.model_dump(mode="json")
                        self.assertTrue(result.content)
                    for arguments in ({"query": "disc", "limit": 101}, {"query": "", "limit": 1}):
                        result = await client.call_tool("catalogue_search", arguments)
                        self.assertTrue(result.isError)
                    evidence["invalid_search_rejected"] = True
            after = database.stat()
            self.assertEqual((before.st_size, before.st_mtime_ns), (after.st_size, after.st_mtime_ns))
            evidence["database_unchanged"] = True
            evidence["transport"] = "local subprocess stdio"
            evidence["gameplay_verified"] = False
            (BASE / "mcp-protocol-validation.json").write_text(
                json.dumps(evidence, indent=2, ensure_ascii=True), encoding="utf-8",
            )

        asyncio.run(asyncio.wait_for(exercise(), timeout=60))


if __name__ == "__main__":
    unittest.main()
