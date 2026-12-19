import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from check_architecture import PIN, FOUNDATION_URL, VIBE_D_CONSTRAINT, check_ecosystem_pin
from foundation_canary import prepare, verify


class FoundationCanaryTests(unittest.TestCase):
    def fixture(self, root):
        framework = root / "framework"
        foundation = root / "foundation"
        (framework / "core").mkdir(parents=True)
        (framework / ".github/workflows").mkdir(parents=True)
        foundation.mkdir()
        (foundation / "dub.sdl").write_text('name "uim-foundation"\n', encoding="utf-8")
        vibe = f'dependency "vibe-d" version="{VIBE_D_CONSTRAINT}"\n'
        (framework / "dub.sdl").write_text('subPackage "core"\ndependency ":core" version="*"\n' + vibe,
                                           encoding="utf-8")
        manifest = framework / "core/dub.sdl"
        manifest.write_text(f'dependency "uim-foundation" repository="{FOUNDATION_URL}" version="{PIN}"\n' + vibe,
                            encoding="utf-8")
        workflow = framework / ".github/workflows/uim-ecosystem.yml"
        workflow.write_text(f"          - repo: uim-foundation\n            ref: {PIN}\n", encoding="utf-8")
        return framework, foundation, manifest, workflow

    def test_prepare(self):
        with tempfile.TemporaryDirectory() as directory:
            framework, foundation, manifest, workflow = self.fixture(Path(directory))
            lock = framework / "dub.selections.json"
            lock.write_text("{}", encoding="utf-8")
            prepare(framework, foundation)
            self.assertIn('dependency "uim-foundation" path="../../foundation"', manifest.read_text())
            self.assertFalse(lock.exists())
            self.assertIn(PIN, workflow.read_text())
            self.assertEqual('name "uim-foundation"\n', (foundation / "dub.sdl").read_text())

    def test_pin_mismatch(self):
        with tempfile.TemporaryDirectory() as directory:
            framework, foundation, manifest, workflow = self.fixture(Path(directory))
            original = manifest.read_text()
            workflow.write_text(workflow.read_text().replace(PIN, "~main"))
            with self.assertRaisesRegex(ValueError, "Ecosystem Foundation"):
                prepare(framework, foundation)
            self.assertEqual(original, manifest.read_text())
            workflow.write_text(f"          - repo: uim-foundation\n            ref: {PIN}\n")
            for invalid in ("~main", "main", "a" * 40):
                manifest.write_text(original.replace(PIN, invalid))
                with self.assertRaisesRegex(ValueError, "pinned"):
                    prepare(framework, foundation)
            manifest.write_text(original.replace(f'version="{PIN}"', f'version="{PIN}" version="~main"'))
            with self.assertRaisesRegex(ValueError, "pinned"):
                prepare(framework, foundation)
            manifest.write_text(original.replace(PIN, "~main"))
            with patch("check_architecture.PIN", "~main"):
                with self.assertRaisesRegex(ValueError, "pinned"):
                    prepare(framework, foundation)

    def test_duplicate_baseline(self):
        with tempfile.TemporaryDirectory() as directory:
            framework, _, _, workflow = self.fixture(Path(directory))
            original = workflow.read_text()
            workflow.write_text(original + original)
            with self.assertRaisesRegex(ValueError, "Ecosystem Foundation"):
                check_ecosystem_pin(framework)

    def test_verify_resolution(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            framework, foundation, _, _ = self.fixture(root)
            output = root / "resolved.json"
            good = {"name": "uim-foundation", "path": str(foundation)}
            sub = {"name": "uim-foundation:core", "path": str(foundation / "core")}
            output.write_text(json.dumps({"packages": [good, sub]}))
            verify(foundation, output)
            for packages in ([], [sub], [dict(good, path=str(framework))],
                             [good, dict(sub, path=str(framework))]):
                output.write_text(json.dumps({"packages": packages}))
                with self.assertRaises(ValueError):
                    verify(foundation, output)


if __name__ == "__main__":
    unittest.main()
