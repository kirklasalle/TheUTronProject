import struct
import unittest

from curate_maps import CurationError
from restore_vertex_slots import restore_slots


class SlotTests(unittest.TestCase):
    def mesh(self) -> bytes:
        data = bytearray(48 + 32)
        struct.pack_into("<HH", data, 0, 2, 3)
        struct.pack_into("<HHH", data, 48, 0, 1, 2)
        struct.pack_into("<HHH", data, 64, 2, 1, 0)
        data[78] = 1
        return bytes(data)

    def test_preserves_all_bytes_except_material_slots(self) -> None:
        source = self.mesh()
        result = restore_slots(source, {0: 1, 1: 2})
        expected = bytearray(source)
        expected[62], expected[78] = 1, 2
        self.assertEqual(result, expected)

    def test_rejects_truncated_table(self) -> None:
        with self.assertRaises(CurationError):
            restore_slots(self.mesh()[:-1], {0: 1, 1: 2})

    def test_rejects_unmapped_slot(self) -> None:
        with self.assertRaises(CurationError):
            restore_slots(self.mesh(), {0: 1})

    def test_rejects_bad_vertex(self) -> None:
        data = bytearray(self.mesh())
        struct.pack_into("<H", data, 48, 3)
        with self.assertRaises(CurationError):
            restore_slots(data, {0: 1, 1: 2})


if __name__ == "__main__":
    unittest.main()
