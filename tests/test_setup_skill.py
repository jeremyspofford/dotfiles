"""Validate the dotfiles interactive setup skill for frontmatter and public repo hygiene."""

import pathlib
import re
import unittest

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
FORBIDDEN_PATTERNS = [
    ("hardcoded macOS user path", re.compile(r"/Users/[^/\s\"']+")),
    ("hardcoded Linux user path", re.compile(r"/home/[^/\s\"']+")),
    ("hardcoded Windows user path", re.compile(r"[A-Za-z]:\\Users\\[^\\\s\"']+")),
    ("token or secret prefix", re.compile(r"\b(ghp_|gho_|AIza|AKIA)[A-Za-z0-9_-]{8,}|BEGIN [A-Z ]*PRIVATE KEY")),
    ("em dash", re.compile(r"\u2014")),
    ("en dash", re.compile(r"\u2013")),
]


class SetupSkillTest(unittest.TestCase):
    def test_dotfiles_setup_skill_frontmatter_and_hygiene(self):
        skill = REPO_ROOT / ".agents" / "skills" / "dotfiles-setup" / "SKILL.md"
        self.assertTrue(skill.is_file(), "dotfiles-setup SKILL.md is missing")
        text = skill.read_text(encoding="utf-8")
        self.assertTrue(text.startswith("---\n"), "SKILL.md missing YAML frontmatter start")
        parts = text.split("---\n", 2)
        self.assertGreaterEqual(len(parts), 3, "SKILL.md missing YAML frontmatter end")
        fm = parts[1]
        self.assertRegex(fm, r"(?m)^name:\s*dotfiles-setup\s*$")
        self.assertRegex(fm, r"(?m)^description:\s*\S+")

        scan_files = [skill, REPO_ROOT / "README.md", REPO_ROOT / "STATE.md"]
        for pkg in ("nvim", "tmux", "herdr", "mise"):
            pkg_dir = REPO_ROOT / "packages" / pkg
            self.assertTrue(pkg_dir.is_dir(), f"missing packages/{pkg}")
            scan_files.extend(p for p in pkg_dir.rglob("*") if p.is_file())

        for path in scan_files:
            body = path.read_text(encoding="utf-8")
            for label, pattern in FORBIDDEN_PATTERNS:
                self.assertIsNone(
                    pattern.search(body),
                    f"{path.relative_to(REPO_ROOT)} contains {label}",
                )


if __name__ == "__main__":
    unittest.main()
