# Inventory: Mac AI Agent Configs (`Jeremys-MacBook-Pro.local`)

Taken 2026-12-17 on `Jeremys-MacBook-Pro.local` (macOS, Darwin 27.2.0, arm64).

- Scope: `~/.gemini/GEMINI.md`, `~/.gemini/config` rules, skills, MCP config, sidecar automations, and `~/.claude/CLAUDE.md`.
- No files were copied or modified in this pass.
- Repository note: `jeremyspofford/dotfiles` is currently **public** on GitHub. Items that name employers, clients, internal workflows, or personal emails are flagged below.

## 1. In-scope files

### Global instruction files

| File | Size | Candidate to sync | Flags |
|---|---:|---|---|
| `~/.gemini/GEMINI.md` | 1,414 B | Yes (after path fix) | Hardcodes `/Users/jeremyspofford/Obsidian_Vault` on 3 lines. Replace with `~/Obsidian_Vault` for macOS and Linux portability. No secrets. |
| `~/.claude/CLAUDE.md` | 5,501 B | Optional (retiring Jan 5, 2027) | Uses portable `~/` paths. Contains stale references to old Workbench dotfiles (`~/workspace/dotfiles`) and macOS Keychain. Names employer and client workspaces (`VividCloud`, `Alertventure`, `Aria Labs`) which matters for a public repo. No secrets. |
| `~/CLAUDE.md` | 711 B | No (out of scope / stale) | Home-directory pointer to old `~/workspace/dotfiles/chezmoi/` and `workbench doctor`. |

### Rules under `~/.gemini/config`

| Path | Size | Candidate to sync | Flags |
|---|---:|---|---|
| `~/.gemini/config/rules/` | missing | n/a | Directory does not exist on this Mac. |
| `~/.gemini/config/plugins/migrated-claude-settings/rules/claude-global.md` | 4,294 B | Needs decision | Lives inside the disabled `migrated-claude-settings` plugin. Uses `~/` paths, references macOS tools and old Workbench setup. No secrets. |

### Skills (4 locations found)

| Location | Contents | Total size | Candidate to sync | Flags |
|---|---|---:|---|---|
| `~/.gemini/config/skills/` | 16 symlinks (`twg`, `twg-*`) | 0 B (symlinks) | No | All symlinks point to `/Users/jeremyspofford/.config/twg/skills/*`. Managed by the `twg` CLI installer, not hand-authored dotfiles. |
| `~/.gemini/skills/` | 22 dirs (`screenpipe-*`, 42 files) | 99,004 B | No | Auto-installed by the Screenpipe desktop app (20 include `.screenpipe-starter-v1` markers; `screenpipe-api` is 45,604 B, `screenpipe-cli` is 15,088 B). Tool-managed. |
| `~/.gemini/config/plugins/migrated-claude-settings/skills/` | 31 dirs (112 files) | 457,982 B | Selective only | Plugin is currently disabled in `config.json`. Mix of personal skills (`eli5`, `my-writing-style`, `home-vault`, `tailor-resume`, `interview-prep`, `ponytail*`, `competency-evidence`, `evidence-capture`, `review-change`, `today`), work/GitLab/Jira skills (`glab`, `glab-stack`, `jira`, `request-mr-review`, `timecard`, `timesheet`, `investigating-environments`, `repo-onboard`, `skeleton`), and duplicate `screenpipe-*` skills. `skeleton/` is 247,094 B (71 files) and contains an email reference; `timesheet/SKILL.md` (10,347 B) contains a `gitlab.com` email reference; `screenpipe-api/SKILL.md` contains a macOS `/Users/` path. |
| `~/.agents/skills/` | 2 regular dirs (`find-skills` 5,472 B, `herdr` 15,171 B) + 17 symlinks + `.skill-lock.json` (1,060 B) | 21,703 B (regular) | Optional | Outside `~/.gemini/`, but Antigravity loads skills from here. The 17 symlinks (`16 twg*`, `1 terminal-browser`) point to `/Users/jeremyspofford/...` and are tool-managed. |

### MCP configuration

| File | Size | Candidate to sync | Flags |
|---|---:|---|---|
| `~/.gemini/config/mcp_config.json` | 366 B | **No (as-is)** | **SECRET**: contains literal `SCREENPIPE_LOCAL_API_KEY`. **Machine/OS-specific**: hardcodes `"command": "/Applications/screenpipe.app/Contents/MacOS/bun"`. Mutated by Screenpipe (lock file and backup file exist beside it). |
| `~/.gemini/settings.json` | 361 B | **No (as-is)** | **SECRET**: contains literal `SCREENPIPE_LOCAL_API_KEY`. **Machine/OS-specific**: hardcodes `/Applications/screenpipe.app/Contents/MacOS/bun`. Mutated by Screenpipe (`.screenpipe.lock` beside it). |
| `~/.gemini/config/mcp_config.json.screenpipe.lock` | 0 B | No | Runtime lock file. |
| `~/.gemini/config/mcp_config.json.screenpipe-backup-1797425360` | 0 B | No | Tool backup file. |
| `~/.gemini/settings.json.screenpipe.lock` | 0 B | No | Runtime lock file. |

### Sidecar automations (`~/.gemini/config/sidecars/*/sidecar.json`)

7 sidecars total (11,507 B). Enable/disable state is stored in `~/.gemini/config/config.json`, not in `sidecar.json`, so dropping a `sidecar.json` onto a new machine starts it disabled by default.

| Sidecar | Size | Schedule (`America/New_York`) | Enabled on Mac | Flags |
|---|---:|---|---|---|
| `monthly-subscription-check/sidecar.json` | 1,067 B | `23 8 1 * *` | Yes | macOS-only `osascript` notification in prompt and `agent_permissions`. |
| `morning-standup-prep/sidecar.json` | 1,909 B | `0 9 * * 1-5` | Yes | Hardcodes `/Users/jeremyspofford/workspace` and `file:///Users/jeremyspofford/workspace`. Uses macOS `osascript`, local `screenpipe` MCP, and work tools (`twg`, `glab`). |
| `portfolio-pr-check/sidecar.json` | 1,240 B | `30 8 * * 1-5` | Yes | **Clean and portable.** No `/Users/` path, no `osascript`, no secrets. Requires `gh`. |
| `resume-monthly-review/sidecar.json` | 2,167 B | `50 8 1 * *` | Yes | Hardcodes 5 `/Users/jeremyspofford/...` paths (`Obsidian_Vault`, `workspace/personal/portfolio`, `workspace/worklog.md`, `.local/share/portfolio-monthly/collect-git.sh`, `workspace_uris`). Uses `osascript` and `screenpipe`. |
| `screenpipe-summary-macbook/sidecar.json` | 1,639 B | `7 9,12,15,18,21 * * *` | Yes | **Machine-specific by design** (`macbook` in sidecar ID and output path `AI/gemini/Screenpipe/macbook/`). Hardcodes `/Users/jeremyspofford/Obsidian_Vault`. Do not sync verbatim to other hosts. |
| `timecard-summary/sidecar.json` | 2,769 B | `59 11 28-31 * 5` | Yes | Hardcodes `/Users/jeremyspofford/workspace` and `/Users/jeremyspofford/workspace/worklog.md` plus `workspace_uris`. Uses `osascript` and `screenpipe`. |
| `weekly-content-ideas/sidecar.json` | 716 B | `54 8 * * 1` | No | macOS-only `osascript` in `agent_permissions`. Otherwise portable. |

## 2. Inspected and excluded (state, caches, logs, credentials, third-party bundles)

### Under `~/.gemini/`

| Path | Size | Files | Why excluded |
|---|---:|---:|---|
| `~/.gemini/config/config.json` | 13,177 B | 1 | Machine-rewritten state: contains `remoteControlHostname` (`jeremys-macbook-pro-local-vivid-surge`), 9 machine-generated `projectId` UUIDs, hardcoded `/Users/jeremyspofford/...` permission grants, and plugin install timestamps. |
| `~/.gemini/config/projects/` | 5,621 B | 11 | Per-project UUID JSON files containing `/Users/jeremyspofford/...` paths. |
| `~/.gemini/config/plugins/` (25 marketplace plugins) | 39,890,253 B | 2,284 | Third-party installed bundles (12 enabled, 15 disabled including `migrated-claude-settings`). Reinstall from marketplace rather than vendoring in dotfiles. |
| `~/.gemini/config/node_modules/` | 40,015 B | 5 | Runtime `sidecar_sdk` dependency. |
| `~/.gemini/config/.migrated` | 0 B | 1 | Migration marker. |
| `~/.gemini/antigravity/` | 292,403,378 B | 4,442 | Runtime state: `brain/`, `cache/`, `conversations/`, `conversation_summaries.db`, `plugin_bin/`, `plugin_data/`, `log/`, `daemon/`, `installation_id`, `sidecar_data/`, `worktrees/`. |
| `~/.gemini/antigravity-backup/` | 1,444,659 B | 137 | Local backup directory. |
| `~/.gemini/antigravity-ide/` | 1,572,415 B | 153 | Local IDE runtime state. |
| `~/.gemini/bin/` | 287,481,248 B | 2 | Local binaries. |
| `~/.gemini/python-runtime/` | 58,079,021 B | 1,377 | Managed Python runtime and lock files. |
| `~/.gemini/users/` | 787,549 B | 52 | Account/user state. |
| `~/.gemini/logs/` | 2,324 B | 1 | Runtime logs. |
| `~/.gemini/tasks/`, `sandbox/`, lock/session files | 0 B | 4 | Ephemeral runtime files. |

### Under `~/.claude/`

| Path | Size | Files | Why excluded |
|---|---:|---:|---|
| `~/.claude/.credentials.json` | 5,083 B | 1 | **CREDENTIALS.** Never copy or commit. |
| `~/.claude/settings.json` | 8,530 B | 1 | Contains an email address, `/Users/jeremyspofford/...` hook paths, and local permissions. |
| `~/.claude/.claude.json` | 469 B | 1 | Local runtime state. |
| `~/.claude/CLAUDE.md.bak-2026-12-02`, `settings.json.bak-2026-12-01` | 11,772 B | 2 | Local backups. |
| `~/.claude/commands/` | 2,060 B | 2 | `request_mr_review.md` (1,852 B) and `today.md` (208 B); already migrated to `migrated-claude-settings/skills/`. |
| `~/.claude/hooks/`, `statusline-command.sh`, `rm-guard/`, `scheduled-tasks/` | 108,528 B | 16 | Out of requested scope (Claude retiring Jan 5, 2027). |
| `~/.claude/projects/`, `plugins/`, `security/`, `skills/`, `cache/`, `file-history/`, `backups/`, `debug/`, `shell-snapshots/`, `history.jsonl`, `sessions/`, `telemetry/`, `stats-cache.json`, etc. | ~2.28 GB | ~18,900 | Sessions, history, caches, logs, third-party plugins, and runtime state. |

## 3. Summary of flags

1. **Secrets found**: `SCREENPIPE_LOCAL_API_KEY` is stored in plaintext in both `~/.gemini/config/mcp_config.json` and `~/.gemini/settings.json`. `~/.claude/.credentials.json` holds Claude OAuth credentials. None of these can enter git.
2. **Hardcoded macOS paths**: `/Users/jeremyspofford/...` appears in `~/.gemini/GEMINI.md`, 4 of 7 `sidecar.json` files, all 16 `~/.gemini/config/skills/twg*` symlinks, and `~/.gemini/config/config.json`. `/Applications/screenpipe.app/Contents/MacOS/bun` appears in both MCP JSON files.
3. **macOS-only commands and host-specific jobs**: 5 of 7 sidecars call `osascript` for desktop notifications, 4 depend on local `screenpipe` MCP, and `screenpipe-summary-macbook` is tied to this specific host's vault subfolder.
4. **Public repo exposure**: `jeremyspofford/dotfiles` is public. `~/.claude/CLAUDE.md` names employer and client workspaces, several sidecars reference personal schedules and work tools (`twg`, `glab`), and `migrated-claude-settings/skills/{timesheet,skeleton}` contain email references and boilerplate that should be reviewed before publishing.
5. **Obsidian vault help-registry drift (read-only observation)**: `AI/rules/AGENT-HELP.md` currently lists only `Portfolio PR Check` (paused) under Antigravity schedules, while this Mac has 6 of 7 sidecars enabled in `~/.gemini/config/config.json`. The vault was not edited during this inventory; per the help rule, any intentional schedule change should update `AI/rules/AGENT-HELP.md` and `AI/gemini/HELP.md` in the same pass.
