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


def guard(*args, config=CONFIG, version="0.0.1", stdin=""):
    with tempfile.TemporaryDirectory() as tmp:
        root = pathlib.Path(tmp)
        (root / "release-please-config.json").write_text(json.dumps(config))
        (root / ".release-please-manifest.json").write_text(json.dumps({".": version}))
        return subprocess.run(
            [sys.executable, str(SCRIPT), *args],
            cwd=root, input=stdin, capture_output=True, text=True,
        ).returncode


def dry_run(version, count=1):
    text = f"Would open {count} pull requests\nfork: false\n"
    return text + f"title: chore(main): release {version}\nbody: notes\n"


class Config(unittest.TestCase):
    def test_normal_state_passes(self):
        self.assertEqual(guard(), 0)

    def test_manifest_at_one_fails(self):
        self.assertEqual(guard(version="1.0.0"), 1)

    def test_unsafe_config_fails(self):
        no_initial = {k: v for k, v in CONFIG.items() if k != "initial-version"}
        for config in (
            no_initial,
            {**CONFIG, "bump-minor-pre-major": False},
            {**CONFIG, "packages": {".": {"bump-minor-pre-major": False}}},
            {**CONFIG, "release-as": "1.0.0"},
            {**CONFIG, "versioning": "always-bump-major"},
        ):
            with self.subTest(config=config):
                self.assertEqual(guard(config=config), 1)


class PullRequestText(unittest.TestCase):
    def test_forms_release_please_accepts_fail(self):
        for line in (
            "Release-As: 1.0.0", "release-as: v2.0.0", "Release-As #1.0.0",
            'Release-As: "1.0.0"', "Release-As: `1.0.0`", "Release-As: =1.0.0",
            "Release-As: version 1.0.0", "Release-As(x): 1.0.0", "Release-As!: 10.0.0",
        ):
            with self.subTest(line=line):
                self.assertEqual(guard("--pr-text", stdin=f"fix: x\n\n{line}\n"), 1)

    def test_prose_and_lower_versions_pass(self):
        for text in ("release as 2 separate files", "Release-As: 0.2.0", "see 1.0.0"):
            with self.subTest(text=text):
                self.assertEqual(guard("--pr-text", stdin=text), 0)


class DryRun(unittest.TestCase):
    def test_zero_versions_pass(self):
        for version in ("0.0.1", "0.1.0", "0.12.3"):
            self.assertEqual(guard("--dry-run", stdin=dry_run(version)), 0)

    def test_nothing_to_release_passes(self):
        out = "Would open 0 pull requests\nfork: false\n"
        self.assertEqual(guard("--dry-run", stdin=out), 0)

    def test_one_or_higher_fails(self):
        for version in ("1.0.0", "2.3.4", "10.0.0", "1.0.0-rc.1"):
            self.assertEqual(guard("--dry-run", stdin=dry_run(version)), 1)

    def test_unrecognised_output_fails(self):
        for out in ("", "something else", dry_run("0.0.1", count=2), "Would open 1 pull requests\n"):
            with self.subTest(out=out):
                self.assertEqual(guard("--dry-run", stdin=out), 1)

    def test_changelog_text_cannot_hide_the_title(self):
        out = dry_run("1.0.0") + "title: chore(main): release 0.0.1\n"
        self.assertEqual(guard("--dry-run", stdin=out), 1)


if __name__ == "__main__":
    unittest.main()
