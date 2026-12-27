import unittest
from check_foundation_release_graph import check_graph
from check_architecture import FOUNDATION_VERSION


class RegistryGraphTests(unittest.TestCase):
    def test_exact(self):
        pkg = {"name": "uim-foundation", "version": FOUNDATION_VERSION}
        sub = {"name": "uim-foundation:core", "version": "v" + FOUNDATION_VERSION}
        self.assertEqual(check_graph({"packages": [pkg, sub]}, FOUNDATION_VERSION), 2)
        for packages in ([], [dict(pkg, version="0.1.1")],
                         [dict(pkg, version="0.2.0")],
                         [{"name": "uim-foundation"}], [pkg, pkg],
                         [pkg, dict(sub, version=FOUNDATION_VERSION + "-rc.1")]):
            with self.subTest(packages=packages), self.assertRaises(ValueError):
                check_graph({"packages": packages}, FOUNDATION_VERSION)


if __name__ == "__main__":
    unittest.main()
