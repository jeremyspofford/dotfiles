import json
import pathlib
import subprocess
import sys
import tempfile
import unittest

SCRIPT = pathlib.Path(__file__).parent.parent / "scripts" / "check-version-cap.py"
CONFIG = {
    "initial-version": "0.0.1",
    "bump-minor-pre-major": True,
    "packages": {".": {}},
}


class VersionCap(unittest.TestCase):
    def run_guard(self, config=None, version="0.0.1", commits=("feat: x",), stdin=None):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            (root / "release-please-config.json").write_text(json.dumps(config or CONFIG))
            (root / ".release-please-manifest.json").write_text(json.dumps({".": version}))
            git = ["git", "-c", "user.name=t", "-c", "user.email=t@example.invalid"]
            subprocess.run([*git, "init", "-q"], cwd=root, check=True)
            for message in commits:
                subprocess.run(
                    [*git, "commit", "-q", "--allow-empty", "-m", message], cwd=root, check=True
                )
            args = [sys.executable, str(SCRIPT)] + (["--stdin"] if stdin is not None else [])
            return subprocess.run(
                args, cwd=root, input=stdin or "", capture_output=True, text=True
            ).returncode

    def test_normal_state_passes(self):
        self.assertEqual(self.run_guard(), 0)

    def test_breaking_change_passes_because_config_caps_it(self):
        self.assertEqual(self.run_guard(commits=("feat!: x",)), 0)

    def test_manifest_at_one_fails(self):
        self.assertEqual(self.run_guard(version="1.0.0"), 1)

    def test_missing_premajor_setting_fails(self):
        self.assertEqual(self.run_guard({**CONFIG, "bump-minor-pre-major": False}), 1)

    def test_package_override_fails(self):
        packages = {".": {"bump-minor-pre-major": False}}
        self.assertEqual(self.run_guard({**CONFIG, "packages": packages}), 1)

    def test_missing_initial_version_fails(self):
        config = {k: v for k, v in CONFIG.items() if k != "initial-version"}
        self.assertEqual(self.run_guard(config), 1)

    def test_config_release_as_fails(self):
        self.assertEqual(self.run_guard({**CONFIG, "release-as": "1.0.0"}), 1)

    def test_other_versioning_strategy_fails(self):
        self.assertEqual(self.run_guard({**CONFIG, "versioning": "always-bump-major"}), 1)

    def test_commit_footer_fails(self):
        self.assertEqual(self.run_guard(commits=("chore: x\n\nRelease-As: 1.0.0",)), 1)

    def test_commit_footer_below_one_passes(self):
        self.assertEqual(self.run_guard(commits=("chore: x\n\nRelease-As: 0.2.0",)), 0)

    def test_pull_request_body_fails(self):
        self.assertEqual(self.run_guard(stdin="release-as: v2.0.0"), 1)


if __name__ == "__main__":
    unittest.main()
