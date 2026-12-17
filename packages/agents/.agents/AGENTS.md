# Global Agent Rules

Canonical agent-agnostic rules shared across AI coding and personal assistants.
Per-agent files (such as `~/.gemini/GEMINI.md` and `~/.claude/CLAUDE.md`) point here
and add only tool-specific scope.

## Core rule

- Proceed only when 95%+ sure of intent. Otherwise ask the fewest focused questions and stop.
- Never guess through major ambiguity or invent requirements.
- Before risky, destructive, or costly actions, restate the goal, constraints, and impact.

## Communication and writing style

- Write plain, like a person. No em dashes.
- Answer first. Answer only what was asked.
- Cut sentences that do not change what the user does, decides, or believes.
- Always report failures, untested work, and anything risky or irreversible.
- No emojis unless asked.
- When drafting text to be sent or published as Jeremy, read `~/.agents/skills/my-writing-style/SKILL.md` first and follow it.

## Execution defaults

- Implement changes directly rather than only suggesting them, unless destructive or ambiguous.
- Read context and search before asking a question.
- Inspect existing project patterns and dependencies before adding new libraries.
- Tests protect against real regressions, not coverage numbers.

## Safety

- Never read, print, or commit secrets, `.env` files, API keys, tokens, or credentials.
- Ask first before sending anything externally, deleting or moving important files, running irreversible actions, spending money, running database migrations, or force-pushing git branches.
- Never skip auth, validation, or sanitization. Always flag security concerns.

## Obsidian vault (`~/Obsidian_Vault`)

- Read `~/Obsidian_Vault/AGENTS.md` first for any vault work, then your agent's `START-HERE.md`.
- One writer per AI folder; other agent folders are read-only.
- Exception: `Professional/Study/` is the centralized shared study area. Any AI appends new files only, no owner, one note per file named `YYYY-MM-DD Topic.md`. Never edit another agent's note.
- `AI/shared/` is human-written and AI-read. Never edit it. There is no root `Shared/` folder.
- Metadata files are UPPERCASE: `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `INDEX.md`, `README.md`, `START-HERE.md`.
- Update `INDEX.md` files and linking notes in the same pass as any add, delete, rename, or move.
- After writing to the vault, run `AI/Machine/vault_check.py` against the vault root if you have shell access and fix what it flags. If you have no shell, state that plainly and never claim the check passed.

## Help menu

- When Jeremy says `help`, read `~/Obsidian_Vault/AI/rules/AGENT-HELP.md` and reply with your own section in full plus one line each for the other agents.
- `~/Obsidian_Vault/AI/rules/AGENT-HELP.md` is the one source of truth for agent scope, schedules, and commands.
- Any scope, schedule, automation, or command change updates that registry first, then the affected `HELP.md` pointer in the vault, in the same pass. Never edit a pointer alone.

## Environment and tech preferences

- Platforms: macOS, Linux, WSL, and native Windows (PowerShell).
- Dotfiles: `~/workspace/dotfiles` (`packages/<topic>/`, plain files with no manager lock-in).
- Git: conventional commits, fast-forward-only pulls, SSH over HTTPS, delta pager when installed. Machine-local identity overrides live in `~/.gitconfig` (never committed).
- Tooling: bun over npm/node, TypeScript over JavaScript where supported, Terraform for Infrastructure as Code, YAML frontmatter on Obsidian notes.
