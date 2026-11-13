"""Restore original UE1 material slots after UE Viewer compacts mesh materials."""

from pathlib import Path
import argparse
import struct

from curate_maps import CurationError


def restore_slots(data: bytes, slots: dict[int, int]) -> bytes:
    if len(data) < 48:
        raise CurationError("Truncated vertex-mesh data header")
    triangles, vertices = struct.unpack_from("<HH", data)
    if not triangles or not vertices or len(data) != 48 + triangles * 16:
        raise CurationError("Invalid vertex-mesh triangle table")
    result = bytearray(data)
    for index in range(triangles):
        offset = 48 + index * 16
        if any(vertex >= vertices for vertex in struct.unpack_from("<HHH", data, offset)):
            raise CurationError("Triangle references a nonexistent vertex")
        original = data[offset + 14]
        if original not in slots or not 0 <= slots[original] <= 255:
            raise CurationError(f"Unmapped or invalid material slot: {original}")
        result[offset + 14] = slots[original]
    return bytes(result)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--slots", required=True, help="Explicit mapping, e.g. 0:1,1:2")
    args = parser.parse_args()
    try:
        slots = dict(tuple(map(int, entry.split(":"))) for entry in args.slots.split(","))
        result = restore_slots(args.source.read_bytes(), slots)
        with args.output.open("xb") as stream:
            stream.write(result)
    except (OSError, ValueError) as exc:
        parser.exit(1, f"Mesh slot restoration failed: {exc}\n")


if __name__ == "__main__":
    main()
