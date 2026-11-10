import unittest
from core_engine import parse_hotkeys_config

class TestRacc(unittest.TestCase):
    def test_parser(self):
        conf = "^!t::Run, wt.exe\n#c::Run, calc.exe"
        res = parse_hotkeys_config(conf)
        self.assertEqual(res["total_hotkeys"], 2)

if __name__ == "__main__":
    unittest.main()
