"""Validate plain declarative app manifests under manifests/."""

import pathlib
import re
import tomllib
import unittest

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
MANIFESTS_DIR = REPO_ROOT / "manifests"
FORBIDDEN_PATTERNS = [
    ("hardcoded macOS user path", re.compile(r"/Users/[^/\s\"']+")),
    ("hardcoded Linux user path", re.compile(r"/home/[^/\s\"']+")),
    ("hardcoded Windows user path", re.compile(r"[A-Za-z]:\\Users\\[^\\\s\"']+")),
    ("token or secret prefix", re.compile(r"\b(ghp_|gho_|AIza|AKIA)[A-Za-z0-9_-]{8,}|BEGIN [A-Z ]*PRIVATE KEY")),
    ("em dash", re.compile(r"\u2014")),
    ("en dash", re.compile(r"\u2013")),
]


class ManifestsTest(unittest.TestCase):
    def test_mise_toml_parses_cleanly(self):
        mise_file = REPO_ROOT / "packages" / "mise" / ".config" / "mise" / "config.toml"
        self.assertTrue(mise_file.is_file(), "packages/mise/.config/mise/config.toml missing")
        data = tomllib.loads(mise_file.read_text(encoding="utf-8"))
        self.assertIn("tools", data)
        self.assertGreaterEqual(len(data["tools"]), 1)

    def test_brewfile_syntax(self):
        brewfile = MANIFESTS_DIR / "Brewfile"
        self.assertTrue(brewfile.is_file(), "manifests/Brewfile missing")
        entries = []
        for raw in brewfile.read_text(encoding="utf-8").splitlines():
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            self.assertRegex(
                line,
                r'^(tap|brew|cask|mas)\s+"[^"]+"',
                f"unexpected Brewfile entry: {line}",
            )
            entries.append(line)
        self.assertGreaterEqual(len(entries), 1)

    def test_apt_txt_syntax(self):
        apt_file = MANIFESTS_DIR / "apt.txt"
        self.assertTrue(apt_file.is_file(), "manifests/apt.txt missing")
        entries = []
        for raw in apt_file.read_text(encoding="utf-8").splitlines():
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            self.assertRegex(
                line,
                r"^[a-z0-9][a-z0-9+.-]+$",
                f"unexpected apt package line: {line}",
            )
            entries.append(line)
        self.assertGreaterEqual(len(entries), 1)

    def test_manifests_public_hygiene(self):
        for path in sorted(MANIFESTS_DIR.rglob("*")):
            if not path.is_file():
                continue
            text = path.read_text(encoding="utf-8")
            for label, pattern in FORBIDDEN_PATTERNS:
                self.assertIsNone(
                    pattern.search(text),
                    f"{path.relative_to(REPO_ROOT)} contains {label}",
                )


if __name__ == "__main__":
    unittest.main()
