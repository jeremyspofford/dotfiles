---
name: home-vault
description: Use when working in the home directory (~) on dotfiles, shell config, PowerShell config, git identity, or the Obsidian vault.
---

# Home Directory: Dotfiles and Obsidian Vault Context

Working in `~/` covers personal system configuration, plain dotfiles, shell setup, and Obsidian vault organization.

## Directory Map

| Path | Purpose |
|---|---|
| `~/workspace/` | Code repositories |
| `~/workspace/dotfiles/` | Public dotfiles repository (`packages/<topic>/`, plain files, no manager lock-in) |
| `~/Obsidian_Vault/` | Obsidian notes (read `~/Obsidian_Vault/AGENTS.md` first) |

## Dotfiles Layout

Dotfiles live as plain home-relative files under `~/workspace/dotfiles/packages/`:

| Package | Platforms | Manages |
|---|---|---|
| `packages/shell` | macOS, Linux, WSL | `.zshrc`, `.zshenv`, `.zprofile`, `.bashrc`, `.bash_profile`, `.commonrc`, `.aliases`, `.config/dotfiles/` |
| `packages/powershell` | Native Windows | `Documents/PowerShell/Microsoft.PowerShell_profile.ps1` and Windows PowerShell 5.1 loader |
| `packages/git` | All | `.config/git/config`, `.config/git/ignore` |
| `packages/starship` | All | `.config/starship.toml` |
| `packages/agents` | All | `.agents/AGENTS.md` and `.agents/skills/` |
| `packages/agents-gemini` | All | `.gemini/GEMINI.md` thin pointer |
| `packages/agents-gemini-sidecars` | All (opt-in) | Portable cross-platform `.gemini/config/sidecars/` |
| `packages/agents-claude` | All (opt-in) | `.claude/CLAUDE.md` thin pointer |

Edit source files in `~/workspace/dotfiles/packages/` and apply using the machine's chosen manager (GNU Stow with `--no-folding`, `rsync -aO` / `robocopy`, or `chezmoi import`). Never put secrets, tokens, hardcoded home-directory paths, or employer/client names into the public dotfiles repo.

Run verification after changes:
- POSIX: `bash ~/workspace/dotfiles/tests/apply.sh`
- Windows: `pwsh -NoProfile -File ~/workspace/dotfiles/tests/apply.ps1`
- Unit tests: `python3 -m unittest discover -s ~/workspace/dotfiles/tests -v`

## Machine-Local Files (Never Managed by Dotfiles)

- `~/.gitconfig` (Git identity and credential helpers; overrides `~/.config/git/config`)
- `~/.ssh/*` and `~/.secrets`
- `~/.zshrc.local`, `~/.bashrc.local`, `~/.commonrc.local`, `~/.aliases.local`, `~/.config/dotfiles/domain`
- `~/Documents/PowerShell/Microsoft.PowerShell_profile.local.ps1`
- `~/.gemini/config/config.json`, `~/.gemini/config/mcp_config.json`, `~/.gemini/settings.json`, `~/.gemini/antigravity/`
- `~/.claude/settings.json`, `~/.claude/.credentials.json`, and all agent caches, sessions, and logs

## Obsidian Vault

Always read `~/Obsidian_Vault/AGENTS.md` first, then your agent's `START-HERE.md`. Respect one writer per AI folder (with the `Professional/Study/` append-only exception), update `INDEX.md` and linking notes in the same pass, and run `AI/Machine/vault_check.py` after any vault write when shell access is available.
