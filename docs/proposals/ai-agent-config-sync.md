# Proposal: Manager-Agnostic Dotfiles, AI Agent Config Sync, and App Manifests

Status: **Implemented and evolved into a 3-repo suite (2026-12-17).** Base dotfiles (`shell`, `powershell`, `git`, `starship`) and `manifests/` live in `jeremyspofford/dotfiles`; AI agent configs, selectable `catalog/{skills,sidecars,rules,mcps}/`, and the Obsidian vault starter moved to [jeremyspofford/agent-configs](https://github.com/jeremyspofford/agent-configs). Kept below as the historical architecture proposal and Fleet interface reference.

This proposal covers:
1. A plain-file dotfiles repository layout for macOS, Linux/WSL, and native Windows (PowerShell) with zero manager lock-in and an AI-agent-agnostic core.
2. Plain declarative app manifests paired with Fleet (Layer 1) pluggable backends (design only, not built now).
3. The Fleet interface contract for manager detection, apply, update, and drift reporting across `chezmoi`, GNU Stow, plain copy (`none`), and `other`.
4. New machine setup steps for macOS, Linux/WSL, and Windows PowerShell for each manager choice.
5. Recorded owner decisions from 2026-12-17 and the implementation sequence.

See [docs/inventory/MAC-AI-AGENTS.md](../inventory/MAC-AI-AGENTS.md) for the full Mac inventory and security flags.

## Architecture boundary

- **Layer 0 (`jeremyspofford/dotfiles`)**: Plain dotfiles and plain declarative app manifests in a Git repository. Zero manager logic, zero templates, zero manager metadata files (no `dot_` prefixes, no `.chezmoiroot`, no `.tmpl`, no Stow scripts, no Fleet references).
- **Layer 1 (Fleet, future)**: A separate tool that manages anyone's dotfiles repository using whatever manager they prefer (`chezmoi`, `stow`, `copy`/`none`, or `other`) and optionally runs pluggable package backends (`brew`, `winget`, `apt`, `mise`, `asdf`, default `none`) against plain declarative app manifests. Fleet reads Layer 0; Layer 0 never depends on Fleet.

Rulings updated on implementation: [docs/spec/layer-0-dotfiles.md](../spec/layer-0-dotfiles.md) `L0-1` (plain packages instead of chezmoi-only scaffold) and `L0-8` (opt-in agent-agnostic configs), plus `Q4` in [docs/spec/open-questions.md](../spec/open-questions.md).

---

## 1. Dotfiles repo layout (macOS, Linux/WSL, Windows PowerShell, no lock-in)

### Proposed structure

Group plain files into opt-in topic directories under `packages/`. Inside each package, every file sits at its exact target path relative to `$HOME` (`%USERPROFILE%` on Windows). Plain declarative app manifests live separately under `manifests/` so they never collide with home-directory syncing.

```text
dotfiles/
  packages/
    shell/                              # POSIX shells (macOS, Linux, WSL)
      .aliases
      .bash_profile
      .bashrc
      .commonrc
      .zprofile
      .zshenv
      .zshrc
      .config/
        dotfiles/
          domain.zsh
          interactive.zsh
          platform.zsh
          aliases/
            core.zsh
    powershell/                         # Native Windows PowerShell (opt-in)
      Documents/
        PowerShell/
          Microsoft.PowerShell_profile.ps1
        WindowsPowerShell/
          Microsoft.PowerShell_profile.ps1   # thin loader sourcing PowerShell 7 profile if present
    git/                                # Shared Git defaults (all OSes)
      .config/
        git/
          config
          ignore
    starship/                           # Prompt (all OSes)
      .config/
        starship.toml
    agents/                             # Canonical AI-agent-agnostic core (all OSes)
      .agents/
        AGENTS.md                       # Single source of truth for sanitized global rules
        skills/                         # User-authored, portable personal skills
          eli5/
            SKILL.md
          home-vault/
            SKILL.md
          interview-prep/
            SKILL.md
          my-writing-style/
            SKILL.md
          tailor-resume/
            SKILL.md
    agents-gemini/                      # Thin Gemini / Antigravity adapter
      .gemini/
        GEMINI.md                       # Thin pointer to ~/.agents/AGENTS.md + Gemini specifics
    agents-gemini-sidecars/             # Portable, cross-platform Antigravity sidecars (opt-in)
      .gemini/
        config/
          sidecars/
            monthly-subscription-check/
              sidecar.json
            portfolio-pr-check/
              sidecar.json
            weekly-content-ideas/
              sidecar.json
    agents-claude/                      # Thin Claude adapter (optional, retiring Jan 5, 2027)
      .claude/
        CLAUDE.md                       # Thin pointer to ~/.agents/AGENTS.md + Claude specifics
  manifests/                            # Plain declarative app lists (usable standalone or via Fleet)
    Brewfile                            # macOS / Linuxbrew (brew bundle)
    winget.json                         # Windows (winget import)
    apt.txt                             # Debian / Ubuntu / Pop!_OS / WSL
    mise.toml                           # Optional runtime/CLI versions (never required by dotfiles)
  docs/
    examples/
      mcp_config.example.json           # Secret-free reference only, never applied
      gitconfig.example
    inventory/
    proposals/
    spec/
  tests/
```

### AI-agent-agnostic design (`packages/agents/` + thin adapters)

To avoid duplicating rules and skills across AI tools (and to make adding or retiring an agent trivial):

1. **Canonical core (`packages/agents/`)**:
   - `~/.agents/AGENTS.md` holds all portable, sanitized global rules: communication style, plain writing (no em dashes), safety rules, Obsidian vault rules (using `~/Obsidian_Vault`), tech preferences, and the help-menu rule. Zero employer/client names, zero hardcoded `/Users/<name>/` paths, zero secrets.
   - `~/.agents/skills/<skill>/SKILL.md` holds user-authored, portable personal skills. Antigravity already discovers `~/.agents/skills/` natively, and other agents can read skills from the same single directory.
2. **Thin per-agent adapters (`packages/agents-gemini/`, `packages/agents-claude/`, future `packages/agents-codex/`, etc.)**:
   - `~/.gemini/GEMINI.md` is a short pointer: "Read `~/.agents/AGENTS.md` first", plus only the Gemini/Antigravity-specific lines (vault write folder `AI/gemini/`, help-menu section `Antigravity` / `Gemini app`, and `AI/gemini/HELP.md`).
   - `~/.claude/CLAUDE.md` is a short pointer: "Read `~/.agents/AGENTS.md` first", plus only the Claude-specific lines (vault write folder `AI/Claude/`, help-menu section `Claude, retiring`, and `AI/Claude/HELP.md`). When Claude retires on Jan 5, 2027, simply stop applying `agents-claude`; no rules or skills are lost.
   - Tool-specific features stay in their own opt-in package (for example `packages/agents-gemini-sidecars/` for Antigravity cron sidecars).
3. **Public repo hygiene**:
   - `jeremyspofford/dotfiles` stays **public**.
   - Client/employer names (`VividCloud`, `Alertventure`, `Aria Labs`), internal work tools (`twg`, `glab`), work skills (`timesheet`, `skeleton`), and host-specific jobs (`screenpipe-summary-macbook`) stay out of this public repo (either machine-local or in a separate private overlay repo using the exact same `packages/<topic>/` layout).

### Why `packages/<topic>/` with literal filenames

1. **Zero manager lock-in**:
   - **Plain copy (`rsync` on macOS/Linux, `Copy-Item`/`robocopy` on Windows)** copies `packages/<pkg>/` directly into `$HOME` with no renaming.
   - **GNU Stow** treats `packages/` as its stow directory (`stow --no-folding -d packages -t ~ shell git starship agents agents-gemini`) with no custom scripts.
   - **chezmoi** cannot read literal `.zshrc` directly from a source directory because leading-dot files are reserved for `.chezmoi*` control files. Keeping `dot_` prefixes in the repo would break both Stow and plain copy. Keeping literal filenames leaves the repo neutral, and chezmoi imports any package cleanly into its local source directory (`COPYFILE_DISABLE=1 tar` + `chezmoi import --destination ~`), or Fleet translates plain packages into a local chezmoi source mirror.
2. **Clean platform separation without templates**:
   - macOS and Linux/WSL apply `shell git starship agents agents-gemini` (skipping `powershell`).
   - Native Windows applies `powershell git starship agents agents-gemini` (skipping `shell`).
   - No `.chezmoiignore` or Go template conditionals are needed.
3. **Safe coexistence with tool-mutated directories**:
   - `~/.gemini/` and `~/.gemini/config/` hold hundreds of megabytes of runtime state (`antigravity/`, `plugins/`, `config.json`, `projects/`, `mcp_config.json`). With Stow, always pass `--no-folding` so Stow symlinks individual managed files instead of symlinking whole directories into the Git checkout. With `rsync`, `Copy-Item`, and `chezmoi`, unmanaged files are left untouched.

### Cross-platform rules without templates

| Area | How it stays portable without templates |
|---|---|
| POSIX shell | Runtime `uname -s` detection inside `.config/dotfiles/platform.zsh` (already implemented). Machine-only overrides live in unmanaged `*.local` files. |
| Native Windows PowerShell | Opt-in `packages/powershell/` package. Loads optional `Microsoft.PowerShell_profile.local.ps1` if present for machine-only settings. Activates `starship` only if installed on `PATH`, installs nothing. |
| Git config | Shared defaults live in `.config/git/config`. `~/.gitconfig` belongs to the machine (identity, credential helper). Remove `home/create_dot_gitconfig.tmpl` and document a one-time `git config --global` step. |
| AI agent rules and skills | Canonical `~/.agents/AGENTS.md` and `~/.agents/skills/` use `~/` paths (`~/Obsidian_Vault`). Thin `~/.gemini/GEMINI.md` and `~/.claude/CLAUDE.md` pointers reference `~/.agents/AGENTS.md`. |
| Sidecar automations | Remove hardcoded `/Users/jeremyspofford/...` paths and macOS-only `osascript` calls from shared sidecars (use a portable notification note: notify if a local desktop notifier is available, otherwise print summary). Keep host-specific jobs like `screenpipe-summary-macbook` out of shared packages. |
| MCP config | Do **not** manage `~/.gemini/config/mcp_config.json` or `~/.gemini/settings.json` directly. Both hold `SCREENPIPE_LOCAL_API_KEY`, hardcode `/Applications/screenpipe.app/Contents/MacOS/bun`, and are actively rewritten by Screenpipe. Keep a secret-free `docs/examples/mcp_config.example.json` as reference. |
| Antigravity runtime config | Never manage `~/.gemini/config/config.json`, `projects/`, `plugins/`, or `~/.gemini/antigravity/`. |

### Plain declarative app manifests (`manifests/`)

Per `L0-6` and `L1-2`, dotfiles installs and pins nothing automatically. Putting plain, native package lists in `manifests/` keeps application configuration clean and tool-independent:

- Each manifest is a standard file understood directly by its native package manager (`Brewfile` for `brew bundle`, `winget.json` for `winget import`, `apt.txt` for `apt`, `mise.toml` for `mise`).
- Anyone can run a manifest manually on a new machine with zero Fleet dependency.
- When Fleet is rebuilt later, Fleet's pluggable tool backends (`brew`, `winget`, `apt`, `mise`, `asdf`, default `none`) read these same manifests, report drift against installed packages, and install only when a backend is explicitly enabled for that machine or profile.
- Private or work-only app lists can live in a separate private overlay repo using the same `manifests/` structure.

---

## 2. Fleet interface (design contract, not built now)

Fleet (Layer 1) lives in its own repository. Its job is to manage **any** dotfiles repository (plain layout like this one, or another user's native chezmoi/Stow/custom repo) plus optional pluggable app backends on **any** host (macOS, Linux/WSL, native Windows).

### Core model

Fleet keeps all manager configuration and state outside the dotfiles repository:
- Config: `~/.config/fleet/config.toml` (dotfiles repo URL/path, optional private overlay repo, chosen dotfiles manager or `"auto"`, selected packages, enabled tool backends defaulting to `none`, optional custom driver commands).
- State: `~/.local/state/fleet/` (local cache of dotfiles repo, applied file manifest for `copy` mode, generated source mirror for `chezmoi` on plain repos).

### Manager detection (`detect`)

Fleet resolves the dotfiles manager in strict precedence order:

1. **Explicit user config**: `manager = "chezmoi" | "stow" | "copy" | "other"` in `~/.config/fleet/config.toml` always wins.
2. **Native repo markers** (when `manager = "auto"`):
   - `.chezmoiroot`, `.chezmoiignore`, `.chezmoi.toml.tmpl`, or top-level `dot_*` files -> `chezmoi` (mode: `native`).
   - `.stow-local-ignore` or `.stowrc` -> `stow`.
   - `packages/<name>/` with literal dotfiles (plain layout) -> inspect installed tools in preference order (`stow` on POSIX, then `chezmoi`, then fallback `copy`), or ask once on first init and save the choice in `~/.config/fleet/config.toml`.
3. **Fallback**: `copy` (uses `rsync`/`cp` on POSIX, `Copy-Item` on Windows; zero third-party manager required).

### Dotfiles driver interface contract

Every dotfiles manager backend implements four operations with uniform semantics and exit codes (`0` = clean/success, `1` = runtime error, `2` = drift or conflict detected):

| Operation | `chezmoi` | `stow` (macOS/Linux/WSL) | `copy` (`none`, all OSes) | `other` (plugin contract) |
|---|---|---|---|---|
| **Detect** | Checks native markers (`.chezmoiroot`, `dot_*`) or plain layout + `chezmoi` on `PATH`. | Checks `stow` on `PATH` and `packages/<pkg>/` layout. | Always available (fallback on POSIX and Windows). | Configured `driver` command exits `0` on `detect <repo>`. |
| **Apply** | **Native repo**: `chezmoi --source <repo> apply`. **Plain repo**: Fleet mirrors selected `packages/<pkg>/` into `~/.local/state/fleet/chezmoi-source/` (translating `.foo` to `dot_foo`), then runs `chezmoi --source <mirror> apply`. | Runs `stow --no-folding --restow -d <repo>/packages -t "$HOME" <packages...>`. Fails cleanly before overwriting unmanaged files unless `--adopt` or `--force` is passed. | Copies each selected package into `$HOME` (`rsync -a` on POSIX, atomic copy on Windows) and writes source + target SHA-256 hashes to `~/.local/state/fleet/manifest.json`. | Runs `<driver> apply --repo <repo> --target "$HOME" --packages <csv> [--dry-run]`. |
| **Update** | `git -C <repo> pull --ff-only`, refreshes mirror if plain repo, then runs `apply` (or `drift` first if policy is check-and-notify). | `git -C <repo> pull --ff-only`, then `stow --no-folding --restow` for selected packages. Prunes stale symlinks pointing into `<repo>` whose source files were deleted. | `git -C <repo> pull --ff-only`, diffs new source hashes against `manifest.json` and live `$HOME` hashes. Overwrites clean targets, stops and reports conflicts on locally edited targets, removes files deleted from repo only if target still matches last applied hash. | `git -C <repo> pull --ff-only`, then runs `<driver> update --repo <repo> --target "$HOME" --packages <csv>`. |
| **Drift** | **Native**: `chezmoi --source <repo> status`. **Plain**: refresh mirror, then `chezmoi --source <mirror> status`. Reports exact added/modified/deleted targets. | Walks every file in selected `packages/<pkg>/` and checks `$HOME/<rel>`: reports `missing`, `wrong-target`, `unmanaged-collision`, and broken symlinks pointing into `<repo>`. | Compares 3 hashes per file (repo HEAD, last-applied `manifest.json`, live `$HOME` file) to classify exact drift state: `clean`, `source-ahead`, `target-modified`, `both-diverged`, `missing`, or `deleted-upstream`. | Runs `<driver> drift --repo <repo> --target "$HOME" --packages <csv> --json`. |

### Pluggable app backend interface contract (`L1-2`, future)

Alongside dotfiles drivers, Fleet defines a symmetric 4-verb interface for optional app backends (`none`, `brew`, `winget`, `apt`, `mise`, `asdf`, or `other`):

| Operation | Contract |
|---|---|
| **Detect** | Checks whether the tool is installed and a matching manifest exists (for example `manifests/Brewfile` + `brew` on `PATH`). |
| **Adopt** | Reads currently installed apps/versions and records them into the manifest without overwriting existing pinned entries (`L1-3`). |
| **Apply** | Installs missing apps from the manifest when that backend is enabled for the machine (no-op when backend is `none`). |
| **Drift** | Reports missing or extra/outdated apps compared to the manifest using the same normalized JSON schema and exit codes (`0` clean, `1` error, `2` drift). |

### Standard drift report schema (shared across all drivers)

```json
{
  "manager": "stow",
  "repo_layout": "plain-packages",
  "commit": "01ac8ec",
  "items": [
    {
      "package": "agents",
      "path": ".agents/AGENTS.md",
      "state": "target-modified",
      "detail": "target is a regular file, expected symlink to repo"
    }
  ]
}
```

Allowed `state` values: `clean`, `missing`, `source-ahead`, `target-modified`, `both-diverged`, `conflict`, `deleted-upstream`.

---

## 3. New machine setup steps (macOS, Linux/WSL, and Windows PowerShell)

These steps assume the proposed `packages/<topic>/` layout is in place and work without Fleet.

### macOS and Linux/WSL

#### Common step 0: Clone and pick packages

```bash
mkdir -p ~/workspace
git clone git@github.com:jeremyspofford/dotfiles.git ~/workspace/dotfiles
PKGS="shell git starship agents agents-gemini"
# Optional additions: agents-gemini-sidecars, agents-claude
```

#### Choice A: GNU Stow (macOS and Linux/WSL)

1. Install GNU Stow:
   - macOS: `brew install stow`
   - Ubuntu / Debian / Pop!_OS / WSL: `sudo apt-get update && sudo apt-get install -y stow`
   - Fedora: `sudo dnf install -y stow`
   - Arch: `sudo pacman -S stow`
2. Preview first (dry run):
   ```bash
   stow --no-folding -n -v -d ~/workspace/dotfiles/packages -t "$HOME" $PKGS
   ```
3. Apply:
   ```bash
   stow --no-folding -v -d ~/workspace/dotfiles/packages -t "$HOME" $PKGS
   ```
4. Update later:
   ```bash
   git -C ~/workspace/dotfiles pull --ff-only
   stow --no-folding --restow -v -d ~/workspace/dotfiles/packages -t "$HOME" $PKGS
   ```
5. Check drift: re-run step 2, or run `git -C ~/workspace/dotfiles status`.

#### Choice B: Plain copy / `rsync` (macOS and Linux/WSL, zero manager tools)

1. Preview first (dry run):
   ```bash
   for pkg in $PKGS; do
     rsync -aiO --dry-run ~/workspace/dotfiles/packages/"$pkg"/ "$HOME"/
   done
   ```
2. Apply:
   ```bash
   for pkg in $PKGS; do
     rsync -aiO ~/workspace/dotfiles/packages/"$pkg"/ "$HOME"/
   done
   ```
3. Update later:
   ```bash
   git -C ~/workspace/dotfiles pull --ff-only
   for pkg in $PKGS; do
     rsync -aiO ~/workspace/dotfiles/packages/"$pkg"/ "$HOME"/
   done
   ```
4. Check drift:
   ```bash
   for pkg in $PKGS; do
     (cd ~/workspace/dotfiles/packages/"$pkg" && find . -type f -exec diff -u {} "$HOME"/{} \;)
   done
   ```

#### Choice C: chezmoi (macOS and Linux/WSL, consuming the plain repo without lock-in)

1. Install chezmoi:
   - macOS: `brew install chezmoi`
   - Linux: `sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin"`
2. Initialize local chezmoi state (if not already initialized):
   ```bash
   chezmoi init
   ```
3. Import chosen packages into chezmoi's local source directory (verified on chezmoi `v2.74.1`; `COPYFILE_DISABLE=1` prevents macOS BSD `tar` from adding `._*` AppleDouble files and is harmless on Linux):
   ```bash
   tmp=$(mktemp -d)
   for pkg in $PKGS; do
     COPYFILE_DISABLE=1 tar -C ~/workspace/dotfiles/packages/"$pkg" -cf "$tmp/$pkg.tar" .
     chezmoi import --destination "$HOME" "$tmp/$pkg.tar"
   done
   rm -rf "$tmp"
   ```
4. Preview, apply, and verify:
   ```bash
   chezmoi diff
   chezmoi apply
   chezmoi verify
   ```
5. Update later: `git -C ~/workspace/dotfiles pull --ff-only`, re-run step 3, then `chezmoi diff && chezmoi apply`.

### Native Windows (PowerShell 7+)

#### Common step 0: Clone and pick packages

```powershell
New-Item -ItemType Directory -Force "$HOME\workspace" | Out-Null
git clone git@github.com:jeremyspofford/dotfiles.git "$HOME\workspace\dotfiles"
$Pkgs = @("powershell", "git", "starship", "agents", "agents-gemini")
```

#### Choice A: Plain copy (`robocopy`, zero extra tools)

1. Preview first (dry run `/L`):
   ```powershell
   foreach ($pkg in $Pkgs) {
     robocopy "$HOME\workspace\dotfiles\packages\$pkg" "$HOME" /E /L /NFL /NDL /NJH /NJS
   }
   ```
2. Apply:
   ```powershell
   foreach ($pkg in $Pkgs) {
     robocopy "$HOME\workspace\dotfiles\packages\$pkg" "$HOME" /E /NJH /NJS
   }
   ```
3. Update later: `git -C "$HOME\workspace\dotfiles" pull --ff-only` and re-run step 2.

#### Choice B: chezmoi on Windows

1. Install chezmoi (`winget install twpayne.chezmoi`).
2. Initialize and import chosen packages:
   ```powershell
   chezmoi init
   $tmp = Join-Path $env:TEMP "dotfiles-import"
   New-Item -ItemType Directory -Force $tmp | Out-Null
   foreach ($pkg in $Pkgs) {
     $archive = Join-Path $tmp "$pkg.tar"
     tar -C "$HOME\workspace\dotfiles\packages\$pkg" -cf $archive .
     chezmoi import --destination $HOME $archive
   }
   Remove-Item -Recurse -Force $tmp
   chezmoi diff
   chezmoi apply
   chezmoi verify
   ```

### Common final step: Machine-local setup (all OSes and managers)

1. **Git identity** (stored in `~/.gitconfig`, which overrides `~/.config/git/config`):
   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "you@example.com"
   ```
2. **Optional app installs** (only if wanted on this host):
   - macOS: `brew bundle --file ~/workspace/dotfiles/manifests/Brewfile`
   - Windows: `winget import -i "$HOME\workspace\dotfiles\manifests\winget.json"`
   - Ubuntu / Debian / WSL: install listed packages from `manifests/apt.txt`
3. **Shell local overrides** (optional): `~/.zshrc.local`, `~/.bashrc.local`, `~/.commonrc.local`, `~/.config/dotfiles/domain`, or `Documents\PowerShell\Microsoft.PowerShell_profile.local.ps1`.
4. **AI agent machine-local setup**:
   - Sign in to Antigravity and install desired Marketplace plugins (not stored in dotfiles).
   - If this machine runs Screenpipe, let Screenpipe manage its own local API key in `~/.gemini/config/mcp_config.json` and `~/.gemini/settings.json`.
   - If you installed `agents-gemini-sidecars`, open the Antigravity Automations Dashboard and enable only the automations meant for this host (new sidecars start disabled by default).
   - If you use `twg`, run the `twg` installer so it creates its own local skill symlinks.

---

## 4. Recorded owner decisions (2026-12-17)

All 6 architectural questions were answered by Jeremy on 2026-12-17:

1. **Layout (`L0-1` update)**: Move from chezmoi `home/dot_*` + `.chezmoiroot` + `.tmpl` to plain `packages/<topic>/` with literal filenames (no manager lock-in).
2. **OS scope (`L0-4`)**: Support macOS, Linux/WSL, and native Windows via an opt-in `packages/powershell/` package.
3. **App installs (`L1-2`)**: Plain declarative app manifests (`manifests/`, usable standalone) orchestrated later by Fleet pluggable backends.
4. **Repo visibility and privacy**: Keep `jeremyspofford/dotfiles` public, sanitize synced agent files (`~/` paths, no client/employer names), keep work prompts local or in a private overlay.
5. **AI agent sync model**: Make global rules and personal skills **AI-agent-agnostic** (`packages/agents/` -> `~/.agents/AGENTS.md` and `~/.agents/skills/`), with thin per-agent adapter packages (`packages/agents-gemini/`, `packages/agents-gemini-sidecars/`, `packages/agents-claude/`) pointing back to `~/.agents/`.
6. **Obsidian vault help registry**: Update `AI/rules/AGENT-HELP.md` and `AI/gemini/HELP.md` in a follow-up pass once implementation is complete.

### Planned implementation sequence (next PR after approval of this proposal)

1. Update specs (`docs/spec/layer-0-dotfiles.md`, `docs/spec/layer-1-fleet.md`, `docs/spec/open-questions.md`) to reflect the 2026-12-17 rulings.
2. Migrate existing `home/dot_*` files into `packages/{shell,git,starship}/`, add minimal `packages/powershell/` profile, and remove `.chezmoiroot`, `home/.chezmoiignore`, `home/.chezmoi.toml.tmpl`, and `home/create_dot_gitconfig.tmpl`.
3. Create sanitized `packages/agents/` (`AGENTS.md` + selected personal skills), thin adapters `packages/agents-gemini/` and `packages/agents-claude/`, portable cross-platform `packages/agents-gemini-sidecars/`, and `docs/examples/mcp_config.example.json`.
4. Update `tests/` and `.github/workflows/ci.yml` to test `rsync`, `stow --no-folding`, and `chezmoi import` on macOS and Ubuntu, plus PowerShell `robocopy` and `chezmoi import` on Windows.
5. Update `README.md` and `STATE.md`, then sync `AI/rules/AGENT-HELP.md` and `AI/gemini/HELP.md` in the Obsidian vault in a follow-up pass (running `AI/Machine/vault_check.py`).
