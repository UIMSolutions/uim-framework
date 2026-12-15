import tempfile
import unittest
from pathlib import Path
from check_architecture import check_graph, check_manifests, generated, PIN, FOUNDATION_URL


class ArchitectureTests(unittest.TestCase):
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
            core.write_text(pin.replace(PIN, "main"), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "pinned"):
                check_manifests(root)
            core.write_text(pin, encoding="utf-8")
            oop.write_text(pin, encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "exactly one"):
                check_manifests(root)


if __name__ == "__main__":
    unittest.main()
