import tempfile
import unittest
from pathlib import Path
from check_architecture import check_graph, check_manifests, generated, PIN, FOUNDATION_URL, check_foundation_facades, FOUNDATION_FACADES, ROOT


class ArchitectureTests(unittest.TestCase):
    def test_foundation_facades(self):
        check_foundation_facades(ROOT)
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            with self.assertRaisesRegex(ValueError, "missing Foundation facade"):
                check_foundation_facades(root)
            for relative in FOUNDATION_FACADES:
                path = root / "core/source/uim/core/datatypes" / (relative + ".d")
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes((ROOT / path.relative_to(root)).read_bytes())
            check_foundation_facades(root)
            path.write_bytes(path.read_bytes() + b"\nint duplicate() { return 0; }\n")
            with self.assertRaisesRegex(ValueError, "ownership contract"):
                check_foundation_facades(root)

    def test_graph(self):
        check_graph({"core": [], "oop": ["core"], "service": ["oop"]})
        with self.assertRaisesRegex(ValueError, "cycle"):
            check_graph({"core": ["oop"], "oop": ["core"]})
        with self.assertRaisesRegex(ValueError, "unknown"):
            check_graph({"core": ["missing"]})

    def test_artifacts(self):
        for path in ["core/build/lib.a", "docs/_site/index.html", "x/.dub/cache",
                     "tools/__pycache__/x.pyc", "docs/.jekyll-metadata", "a.OBJ"]:
            self.assertTrue(generated(path), path)
        for path in ["docs/index.md", "core/source/module.d", "dub.selections.json",
                     ".vscode/settings.json", "docs/architecture/build.md"]:
            self.assertFalse(generated(path), path)

    def test_manifests(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "core").mkdir()
            (root / "oop").mkdir()
            (root / "dub.sdl").write_text(
                'subPackage "core"\nsubPackage "oop"\ndependency ":core" version="*"\n'
                'dependency ":oop" version="*"\n', encoding="utf-8")
            core = root / "core/dub.sdl"
            oop = root / "oop/dub.sdl"
            pin = f'dependency "uim-foundation" repository="{FOUNDATION_URL}" version="{PIN}"\n'
            core.write_text(pin, encoding="utf-8")
            oop.write_text('dependency "uim-framework:core" path=".."\n', encoding="utf-8")
            check_manifests(root)
            lock = root / "oop/dub.selections.json"
            lock.write_text('{"versions":{"uim-foundation":{"version":"~main","repository":"' + FOUNDATION_URL + '"}}}', encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "stale Foundation selection"):
                check_manifests(root)
            lock.write_text(lock.read_text().replace("~main", PIN), encoding="utf-8")
            check_manifests(root)
            core.write_text(pin.replace(PIN, "main"), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "pinned"):
                check_manifests(root)
            core.write_text(pin, encoding="utf-8")
            oop.write_text(pin, encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "exactly one"):
                check_manifests(root)


if __name__ == "__main__":
    unittest.main()
