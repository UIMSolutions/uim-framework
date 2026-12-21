import tempfile
import unittest
from pathlib import Path
from check_architecture import (
    check_graph, check_manifests, generated, FOUNDATION_VERSION, FOUNDATION_DEPENDENCY,
    check_foundation_facades, FOUNDATION_FACADES, ROOT, VIBE_D_CONSTRAINT,
    check_service_store_modules,
)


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

    def test_service_store_module_names(self):
        check_service_store_modules(ROOT)
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            path = root / "service/source/uim/service/infrastructure/stores/id/package.d"
            path.parent.mkdir(parents=True)
            correct = ("module uim.service.infrastructure.stores.id;\n"
                       "public import uim.service.persistence.storages.id;\n")
            path.write_text(correct, encoding="utf-8")
            check_service_store_modules(root)
            path.write_text(correct.replace("infrastructure.stores", "authorization.stores"),
                            encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "module/path mismatch"):
                check_service_store_modules(root)
            path.write_text(correct.replace("persistence.storages", "infrastructure.stores"),
                            encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "store facade"):
                check_service_store_modules(root)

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

    def write_manifest_fixture(self, root):
        (root / "core").mkdir()
        (root / "oop").mkdir()
        vibe = f'dependency "vibe-d" version="{VIBE_D_CONSTRAINT}"\n'
        (root / "dub.sdl").write_text(
            'subPackage "core"\nsubPackage "oop"\ndependency ":core" version="*"\n'
            'dependency ":oop" version="*"\n' + vibe, encoding="utf-8")
        core = root / "core/dub.sdl"
        oop = root / "oop/dub.sdl"
        pin = FOUNDATION_DEPENDENCY + "\n"
        core.write_text(pin + vibe, encoding="utf-8")
        oop.write_text('dependency "uim-framework:core" path=".."\n', encoding="utf-8")
        return core, oop

    def test_manifests(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            core, oop = self.write_manifest_fixture(root)
            baseline = core.read_text(encoding="utf-8")
            check_manifests(root)
            core.write_text(baseline.replace(FOUNDATION_VERSION, "main"), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "pinned"):
                check_manifests(root)
            core.write_text(baseline, encoding="utf-8")
            oop.write_text(baseline, encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "exactly one"):
                check_manifests(root)

    def test_registry_dependency_and_selections(self):
        import json
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            core, oop = self.write_manifest_fixture(root)
            baseline = core.read_text(encoding="utf-8")
            for invalid in (
                FOUNDATION_DEPENDENCY.replace("==", "~>"),
                FOUNDATION_DEPENDENCY.replace(FOUNDATION_VERSION, "0.1.1"),
                FOUNDATION_DEPENDENCY + ' repository="git+https://example.invalid/repo.git"',
                FOUNDATION_DEPENDENCY + ' path="../foundation"',
                FOUNDATION_DEPENDENCY + ' version="*"',
            ):
                core.write_text(baseline.replace(FOUNDATION_DEPENDENCY, invalid))
                with self.assertRaisesRegex(ValueError, "pinned"):
                    check_manifests(root)
            core.write_text(baseline.replace(FOUNDATION_DEPENDENCY, ""))
            with self.assertRaisesRegex(ValueError, "exactly one"):
                check_manifests(root)
            core.write_text(baseline)
            lock = root / "dub.selections.json"
            for selection in (FOUNDATION_VERSION, {"version": FOUNDATION_VERSION}):
                lock.write_text(json.dumps({"versions": {"uim-foundation": selection}}))
                check_manifests(root)
            for selection in ("0.1.1", {"version": "0.1.1"},
                              {"version": FOUNDATION_VERSION, "repository": "git+https://example.invalid"},
                              {"version": FOUNDATION_VERSION, "path": "../foundation"}):
                lock.write_text(json.dumps({"versions": {"uim-foundation": selection}}))
                with self.assertRaisesRegex(ValueError, "stale Foundation selection"):
                    check_manifests(root)

    def test_vibe_d_constraint(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            core, oop = self.write_manifest_fixture(root)
            check_manifests(root)
            # Validate both aggregate and standalone Core builds against
            # the same baseline, including the former malformed constraint.
            expected = f'dependency "vibe-d" version="{VIBE_D_CONSTRAINT}"'
            for path in (root / "dub.sdl", core):
                original = path.read_text(encoding="utf-8")
                for invalid in ("~>0.10.6", "~>0.10.z", "*", ">=0.10.7"):
                    with self.subTest(path=path, invalid=invalid):
                        path.write_text(
                            original.replace(VIBE_D_CONSTRAINT, invalid), encoding="utf-8")
                        with self.assertRaisesRegex(ValueError, "vibe-d in"):
                            check_manifests(root)
                path.write_text(original.replace(expected, 'dependency "vibe-d"'),
                                encoding="utf-8")
                with self.assertRaisesRegex(ValueError, "vibe-d in"):
                    check_manifests(root)
                path.write_text(original.replace(expected, ""), encoding="utf-8")
                with self.assertRaisesRegex(ValueError, "root and core"):
                    check_manifests(root)
                path.write_text(original, encoding="utf-8")

            original = oop.read_text(encoding="utf-8")
            oop.write_text(original + expected + "\n", encoding="utf-8")
            check_manifests(root)
            oop.write_text(original + 'dependency "vibe-d" version="~>0.10.6"\n',
                           encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "vibe-d in oop"):
                check_manifests(root)


if __name__ == "__main__":
    unittest.main()
