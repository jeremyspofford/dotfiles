"""Validate AI-agent packages for portability, JSON schema, and public repo hygiene."""

import json
import os
import pathlib
import re
import unittest

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
AGENT_PACKAGES = [
    REPO_ROOT / "packages" / "agents",
    REPO_ROOT / "packages" / "agents-gemini",
    REPO_ROOT / "packages" / "agents-gemini-sidecars",
    REPO_ROOT / "packages" / "agents-claude",
]
FORBIDDEN_PATTERNS = [
    ("hardcoded macOS user path", re.compile(r"/Users/[^/\s\"']+")),
    ("hardcoded Linux user path", re.compile(r"/home/[^/\s\"']+")),
    ("hardcoded Windows user path", re.compile(r"[A-Za-z]:\\Users\\[^\\\s\"']+")),
    ("hardcoded macOS app binary", re.compile(r"/Applications/[^\s\"']+")),
    ("macOS-only osascript", re.compile(r"\bosascript\b", re.IGNORECASE)),
    ("local Screenpipe API key", re.compile(r"\bSCREENPIPE_LOCAL_API_KEY\b")),
    ("token or secret prefix", re.compile(r"\b(ghp_|gho_|AIza|AKIA)[A-Za-z0-9_-]{8,}|BEGIN [A-Z ]*PRIVATE KEY")),
    ("email address", re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")),
    ("em dash", re.compile(r"\u2014")),
    ("en dash", re.compile(r"\u2013")),
]


class AgentPackagesTest(unittest.TestCase):
    def test_canonical_and_adapter_pointers(self):
        canonical = REPO_ROOT / "packages" / "agents" / ".agents" / "AGENTS.md"
        self.assertTrue(canonical.is_file(), "canonical AGENTS.md is missing")

        for adapter in [
            REPO_ROOT / "packages" / "agents-gemini" / ".gemini" / "GEMINI.md",
            REPO_ROOT / "packages" / "agents-claude" / ".claude" / "CLAUDE.md",
        ]:
            self.assertTrue(adapter.is_file(), f"adapter missing: {adapter}")
            text = adapter.read_text(encoding="utf-8")
            self.assertIn("~/.agents/AGENTS.md", text, f"{adapter} must point to ~/.agents/AGENTS.md")

    def test_skills_have_frontmatter(self):
        skills_root = REPO_ROOT / "packages" / "agents" / ".agents" / "skills"
        skill_files = sorted(skills_root.glob("*/SKILL.md"))
        self.assertGreaterEqual(len(skill_files), 1, "expected at least one personal skill")
        for sf in skill_files:
            text = sf.read_text(encoding="utf-8")
            self.assertTrue(text.startswith("---\n"), f"{sf} missing YAML frontmatter start")
            parts = text.split("---\n", 2)
            self.assertGreaterEqual(len(parts), 3, f"{sf} missing YAML frontmatter end")
            fm = parts[1]
            self.assertRegex(fm, r"(?m)^name:\s*\S+", f"{sf} missing frontmatter name")
            self.assertRegex(fm, r"(?m)^description:\s*\S+", f"{sf} missing frontmatter description")

    def test_sidecars_and_examples_valid_json(self):
        sidecars = sorted(
            (REPO_ROOT / "packages" / "agents-gemini-sidecars").rglob("sidecar.json")
        )
        self.assertGreaterEqual(len(sidecars), 1, "expected at least one portable sidecar")
        for sc in sidecars:
            data = json.loads(sc.read_text(encoding="utf-8"))
            for key in ("builtin", "args", "display_name", "description"):
                self.assertIn(key, data, f"{sc} missing key {key}")
            self.assertEqual(data["builtin"], "schedule")
            self.assertIsInstance(data["args"], list)
            self.assertGreaterEqual(len(data["args"]), 4)

        mcp_example = REPO_ROOT / "docs" / "examples" / "mcp_config.example.json"
        mcp_data = json.loads(mcp_example.read_text(encoding="utf-8"))
        self.assertIn("mcpServers", mcp_data)

    def test_public_repo_hygiene_and_portability(self):
        patterns = list(FORBIDDEN_PATTERNS)
        extra_terms = os.environ.get("DOTFILES_FORBIDDEN_TERMS", "")
        for term in (t.strip() for t in extra_terms.split(",") if t.strip()):
            patterns.append((f"custom forbidden term {term!r}", re.compile(re.escape(term), re.IGNORECASE)))

        files = []
        for pkg in AGENT_PACKAGES:
            files.extend(p for p in pkg.rglob("*") if p.is_file())
        files.append(REPO_ROOT / "docs" / "examples" / "mcp_config.example.json")

        for path in sorted(files):
            text = path.read_text(encoding="utf-8")
            for label, pattern in patterns:
                self.assertIsNone(
                    pattern.search(text),
                    f"{path.relative_to(REPO_ROOT)} contains {label}",
                )


if __name__ == "__main__":
    unittest.main()
