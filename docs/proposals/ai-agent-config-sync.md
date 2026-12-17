# Proposal: Manager-Agnostic Dotfiles and AI Agent Config Sync

Status: **Proposal awaiting owner decisions.** No config files have been copied and no existing rulings have been changed yet.

This proposal covers:
1. A plain-file dotfiles repository layout that works on macOS and Linux with chezmoi, GNU Stow, or plain copy, with zero manager lock-in.
2. The Fleet (Layer 1) interface contract for manager detection, apply, update, and drift reporting (design only, not built now).
3. New machine setup steps for macOS and Linux for each manager choice.
4. Open decisions needed before implementation.

See [docs/inventory/MAC-AI-AGENTS.md](../inventory/MAC-AI-AGENTS.md) for the full Mac inventory and security flags.

## Architecture boundary

- **Layer 0 (`jeremyspofford/dotfiles`)**: Plain dotfiles in a Git repository. Zero manager logic, zero templates, zero manager metadata files (no `dot_` prefixes, no `.chezmoiroot`, no `.tmpl`, no Stow scripts, no Fleet references).
- **Layer 1 (Fleet, future)**: A separate tool that manages anyone's dotfiles repository using whatever manager they prefer (`chezmoi`, `stow`, `copy`/`none`, or `other`). Fleet reads dotfiles; dotfiles never depends on Fleet.

Note on prior rulings: this evolves [docs/spec/layer-0-dotfiles.md](../spec/layer-0-dotfiles.md) rulings `L0-1` (standalone chezmoi scaffold) and `L0-8` (agent configs docs-only), and answers `Q4` in [docs/spec/open-questions.md](../spec/open-questions.md). Those spec docs stay unchanged until you approve the decisions at the end of this proposal.

---

## 1. Dotfiles repo layout (macOS and Linux, no manager lock-in)

### Proposed structure

Group plain files into opt-in topic directories under `packages/`. Inside each package, every file sits at its exact target path relative to `$HOME`.

```text
dotfiles/
  packages/
    shell/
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
    git/
      .config/
        git/
          config
          ignore
    starship/
      .config/
        starship.toml
    agents-gemini/
      .gemini/
        GEMINI.md
        config/
          rules/              # optional, only if promoted from migrated rules
          skills/             # only user-authored, portable skills (no twg symlinks, no screenpipe starters)
    agents-gemini-sidecars/
      .gemini/
        config/
          sidecars/
            portfolio-pr-check/
              sidecar.json
            weekly-content-ideas/
              sidecar.json
            # other portable sidecars only after removing /Users/... and osascript
    agents-claude/            # optional, retiring Jan 5, 2027
      .claude/
        CLAUDE.md
  docs/
    examples/
      mcp_config.example.json # secret-free reference only, never applied
      gitconfig.example
    inventory/
    proposals/
    spec/
  tests/
```

### Why `packages/<topic>/` with literal filenames

1. **Zero manager lock-in**:
   - **Plain copy / `rsync`** copies `packages/<pkg>/` directly into `~/` with no renaming.
   - **GNU Stow** treats `packages/` as its stow directory (`stow --no-folding -d packages -t ~ shell git starship agents-gemini`) with no custom flags or scripts.
   - **chezmoi** cannot read literal `.zshrc` directly from a source directory because chezmoi reserves leading-dot names for `.chezmoi*` control files. Keeping chezmoi `dot_` prefixes in the repo would break both Stow and plain copy. Instead, literal filenames keep the repo neutral, and chezmoi imports any package cleanly into its local source directory (`tar` + `chezmoi import --destination ~`), or Fleet translates plain packages into a local chezmoi source mirror.
2. **No root clutter in `$HOME`**: Putting packages under `packages/` guarantees `README.md`, `STATE.md`, `docs/`, `tests/`, and `.github/` can never be stowed or copied into `~/` by accident.
3. **Selective opt-in per machine**: A headless Linux server can install `shell`, `git`, and `starship` without any AI agent packages. A workstation can include `agents-gemini` and skip `agents-claude`.
4. **Safe coexistence with tool-mutated directories**: `~/.gemini/` and `~/.gemini/config/` contain hundreds of megabytes of runtime state (`antigravity/`, `plugins/`, `config.json`, `projects/`, `mcp_config.json`). With Stow, always pass `--no-folding` so Stow symlinks individual managed files instead of symlinking `~/.gemini/` or `~/.gemini/config/` into the Git checkout. With `rsync` and `chezmoi`, existing unmanaged files in those directories are left untouched.

### Cross-platform macOS and Linux rules (without templates)

Every existing shell, git, and starship file in `home/` already uses zero template syntax. To keep the whole repo template-free across macOS and Linux:

| Area | How it stays portable without templates |
|---|---|
| Shell config | Runtime `uname -s` detection inside `.config/dotfiles/platform.zsh` (already implemented). Machine-only overrides live in unmanaged `*.local` files. |
| Git config | Shared defaults live in `.config/git/config`. `~/.gitconfig` belongs to the machine (identity, credential helper). Remove `home/create_dot_gitconfig.tmpl` and document a one-time `git config --global` step instead. |
| `GEMINI.md` and `CLAUDE.md` | Replace hardcoded `/Users/jeremyspofford/...` with `~/...` (for example `~/Obsidian_Vault`). |
| Sidecar automations | Remove hardcoded `/Users/jeremyspofford/...` paths and macOS-only `osascript` calls from shared sidecars (either use a portable instruction like "notify if a desktop notifier is available, otherwise print summary" or keep macOS/Screenpipe sidecars in a separate macOS-only or private overlay). Never sync host-specific jobs like `screenpipe-summary-macbook` verbatim to other hosts. |
| MCP config | Do **not** manage `~/.gemini/config/mcp_config.json` or `~/.gemini/settings.json` directly. Both hold `SCREENPIPE_LOCAL_API_KEY`, hardcode `/Applications/screenpipe.app/Contents/MacOS/bun`, and are actively rewritten by Screenpipe. Keep a secret-free `docs/examples/mcp_config.example.json` if a reference is useful. |
| Antigravity runtime config | Never manage `~/.gemini/config/config.json`, `projects/`, `plugins/`, or `~/.gemini/antigravity/`. |

### Migration from current `v0.0.1` (`home/dot_*`)

When approved, moving from `v0.0.1` to this layout removes `.chezmoiroot`, `home/.chezmoiignore`, `home/.chezmoi.toml.tmpl`, and `home/create_dot_gitconfig.tmpl`, moves the existing plain files from `home/dot_*` into `packages/{shell,git,starship}/`, and updates `tests/apply.sh` to verify all three apply modes (plain `rsync`, `stow --no-folding`, and `chezmoi import`) in throwaway homes on Ubuntu and macOS CI runners.

---

## 2. Fleet interface (design contract, not built now)

Fleet (Layer 1) lives in its own repository. Its job is to manage **any** dotfiles repository (plain layout like this one, or another user's native chezmoi/Stow/custom repo) on **any** host using the user's chosen manager.

### Core model

Fleet keeps all manager configuration and state outside the dotfiles repository:
- Config: `~/.config/fleet/config.toml` (repo URL/path, chosen manager or `"auto"`, selected packages, optional custom driver commands).
- State: `~/.local/state/fleet/` (local cache of dotfiles repo, applied file manifest for `copy` mode, generated source mirror for `chezmoi` on plain repos).

### Manager detection (`detect`)

Fleet resolves the manager in strict precedence order:

1. **Explicit user config**: `manager = "chezmoi" | "stow" | "copy" | "other"` in `~/.config/fleet/config.toml` always wins.
2. **Native repo markers** (when `manager = "auto"`):
   - `.chezmoiroot`, `.chezmoiignore`, `.chezmoi.toml.tmpl`, or top-level `dot_*` files -> `chezmoi` (mode: `native`).
   - `.stow-local-ignore` or `.stowrc` -> `stow`.
   - `packages/<name>/` with literal dotfiles (plain layout) -> inspect installed tools in preference order (`stow`, then `chezmoi`, then fallback `copy`), or ask once on first init and save the choice in `~/.config/fleet/config.toml`.
3. **Fallback**: `copy` (uses POSIX `cp` / `rsync`, zero third-party manager required).

### Driver interface contract

Every manager backend implements four operations with uniform semantics and exit codes (`0` = clean/success, `1` = runtime error, `2` = drift or conflict detected):

| Operation | `chezmoi` | `stow` | `copy` (`none`) | `other` (plugin contract) |
|---|---|---|---|---|
| **Detect** | Checks native markers (`.chezmoiroot`, `dot_*`) or plain layout + `chezmoi` on `PATH`. | Checks `stow` on `PATH` and `packages/<pkg>/` layout. | Always available (fallback). | Configured `driver` command exits `0` on `detect <repo>`. |
| **Apply** | **Native repo**: `chezmoi --source <repo> apply`. **Plain repo**: Fleet mirrors selected `packages/<pkg>/` into `~/.local/state/fleet/chezmoi-source/` (translating `.foo` to `dot_foo`), then runs `chezmoi --source <mirror> apply`. | Runs `stow --no-folding --restow -d <repo>/packages -t "$HOME" <packages...>`. Fails cleanly before overwriting unmanaged files unless `--adopt` or `--force` is passed. | Copies each selected package into `$HOME` via `rsync -a` (or atomic temp-file copy) and writes source + target SHA-256 hashes to `~/.local/state/fleet/manifest.json`. | Runs `<driver> apply --repo <repo> --target "$HOME" --packages <csv> [--dry-run]`. |
| **Update** | `git -C <repo> pull --ff-only`, refreshes mirror if plain repo, then runs `apply` (or `drift` first if policy is check-and-notify). | `git -C <repo> pull --ff-only`, then `stow --no-folding --restow` for selected packages. Prunes stale symlinks pointing into `<repo>` whose source files were deleted. | `git -C <repo> pull --ff-only`, diffs new source hashes against `manifest.json` and live `$HOME` hashes. Overwrites clean targets, stops and reports conflicts on locally edited targets, removes files deleted from repo only if target still matches last applied hash. | `git -C <repo> pull --ff-only`, then runs `<driver> update --repo <repo> --target "$HOME" --packages <csv>`. |
| **Drift** | **Native**: `chezmoi --source <repo> status`. **Plain**: refresh mirror, then `chezmoi --source <mirror> status`. Reports exact added/modified/deleted targets. | Walks every file in selected `packages/<pkg>/` and checks `$HOME/<rel>`: reports `missing`, `wrong-target` (symlink points elsewhere), `unmanaged-collision` (regular file instead of symlink), and scans `$HOME` managed parents for broken symlinks pointing into `<repo>`. | Compares 3 hashes per file (repo HEAD, last-applied `manifest.json`, live `$HOME` file) to classify exact drift state: `clean`, `source-ahead`, `target-modified`, `both-diverged`, `missing`, or `deleted-upstream`. | Runs `<driver> drift --repo <repo> --target "$HOME" --packages <csv> --json`. |

### Standard drift report schema (shared across all managers)

Every driver emits the same normalized status per managed path so `fleet status` and `fleet update --all` work identically across machines regardless of which manager each machine uses:

```json
{
  "manager": "stow",
  "repo_layout": "plain-packages",
  "commit": "01ac8ec",
  "items": [
    {
      "package": "agents-gemini",
      "path": ".gemini/GEMINI.md",
      "state": "target-modified",
      "detail": "target is a regular file, expected symlink to repo"
    }
  ]
}
```

Allowed `state` values: `clean`, `missing`, `source-ahead`, `target-modified`, `both-diverged`, `conflict`, `deleted-upstream`.

### Why this `other` plugin contract stays small

To plug in `yadm`, `dotbot`, `nix home-manager`, or a personal shell script, a user drops a single executable (or configures 4 commands in `~/.config/fleet/config.toml`) matching the `detect`, `apply`, `update`, `drift` CLI args and exit codes above. Fleet core never needs to hardcode every dotfiles manager on earth.

---

## 3. New machine setup steps (macOS and Linux)

These steps assume the proposed `packages/<topic>/` layout is in place and work without Fleet.

### Common step 0: Clone the repo (macOS and Linux)

```bash
mkdir -p ~/workspace
git clone git@github.com:jeremyspofford/dotfiles.git ~/workspace/dotfiles
cd ~/workspace/dotfiles
```

Pick the packages for this machine (example below installs shell, git, starship, and Gemini agent rules; omit `agents-gemini` on servers or add `agents-gemini-sidecars` where wanted):

```bash
PKGS="shell git starship agents-gemini"
```

### Choice A: GNU Stow (macOS and Linux)

1. Install GNU Stow:
   - macOS: `brew install stow`
   - Ubuntu / Debian / Pop!_OS / WSL: `sudo apt-get update && sudo apt-get install -y stow`
   - Fedora: `sudo dnf install -y stow`
   - Arch: `sudo pacman -S stow`
2. Preview first (dry run, changes nothing):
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
5. Check drift: re-run the `-n -v` dry-run command, or inspect with `git -C ~/workspace/dotfiles status` (because edits to stowed files edit the repo checkout directly).

### Choice B: Plain copy / `rsync` (macOS and Linux, no manager installed)

1. Preview first (dry run):
   ```bash
   for pkg in $PKGS; do
     rsync -ai --dry-run ~/workspace/dotfiles/packages/"$pkg"/ "$HOME"/
   done
   ```
2. Apply:
   ```bash
   for pkg in $PKGS; do
     rsync -ai ~/workspace/dotfiles/packages/"$pkg"/ "$HOME"/
   done
   ```
3. Update later:
   ```bash
   git -C ~/workspace/dotfiles pull --ff-only
   for pkg in $PKGS; do
     rsync -ai ~/workspace/dotfiles/packages/"$pkg"/ "$HOME"/
   done
   ```
4. Check drift (compare live files in `$HOME` against the repo):
   ```bash
   for pkg in $PKGS; do
     (cd ~/workspace/dotfiles/packages/"$pkg" && find . -type f -exec diff -u {} "$HOME"/{} \;)
   done
   ```

### Choice C: chezmoi (macOS and Linux, consuming the plain repo without lock-in)

1. Install chezmoi:
   - macOS: `brew install chezmoi`
   - Linux: `sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$HOME/.local/bin"` (or distro package)
2. Initialize local chezmoi state (if not already initialized):
   ```bash
   chezmoi init
   ```
3. Import chosen packages from the plain repo into chezmoi's local source directory (verified on chezmoi `v2.74.1`; `COPYFILE_DISABLE=1` prevents macOS BSD `tar` from adding `._*` AppleDouble files and is harmless on Linux):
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
5. Update later:
   ```bash
   git -C ~/workspace/dotfiles pull --ff-only
   # Re-run step 3, then `chezmoi diff && chezmoi apply`
   ```

### Common final step: Machine-local setup (all managers)

These items stay local to each machine and are never overwritten by dotfiles:

1. **Git identity** (stored in `~/.gitconfig`, which overrides `~/.config/git/config`):
   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "you@example.com"
   ```
2. **Shell local overrides** (optional): create `~/.zshrc.local`, `~/.bashrc.local`, `~/.commonrc.local`, or `~/.config/dotfiles/domain` (`personal`, `work`, or `client`).
3. **Antigravity / Gemini setup**:
   - Sign in to Antigravity and install desired Marketplace plugins (plugins are not stored in dotfiles).
   - If this machine runs Screenpipe, let Screenpipe manage its own entry and local API key in `~/.gemini/config/mcp_config.json` and `~/.gemini/settings.json`.
   - If you installed `agents-gemini-sidecars`, open the Antigravity Automations Dashboard and enable only the automations that should run on this host (new sidecars start disabled by default, preventing duplicate cron runs across machines).
   - If you use `twg`, run the `twg` setup installer so it creates its own local skill symlinks.

---

## 4. Decisions needed from Jeremy

1. **Confirm ruling change from `L0-1` (chezmoi scaffold) to plain `packages/<topic>/` layout**:
   - Approve replacing `home/dot_*` + `.chezmoiroot` + `.tmpl` with plain literal dotfiles under `packages/{shell,git,starship,agents-gemini,...}/`?
   - Tradeoff: `chezmoi init jeremyspofford/dotfiles` one-liner goes away in favor of `git clone` + `chezmoi import` (or Fleet later), in exchange for true manager independence (Stow, copy, chezmoi, and Fleet all work cleanly).
2. **Public vs private repo for AI agent configs**:
   - `jeremyspofford/dotfiles` is currently **public**.
   - Option A (Recommended): Keep `jeremyspofford/dotfiles` public and sanitize synced agent files (generic paths `~/Obsidian_Vault`, no employer/client names or internal work tools), putting personal/work-specific sidecars and `CLAUDE.md` contexts either in a private overlay repo or machine-local.
   - Option B: Flip `jeremyspofford/dotfiles` to private and sync personal/work-aware prompts directly (still zero secrets/tokens).
3. **Which AI agent files enter the first sync pass**:
   - `~/.gemini/GEMINI.md` (after replacing `/Users/jeremyspofford/Obsidian_Vault` with `~/Obsidian_Vault`): include? (Recommended: yes.)
   - `~/.claude/CLAUDE.md`: include as optional `agents-claude` package, or skip since Claude retires Jan 5, 2027? (Recommended: skip or keep private/sanitized.)
   - `migrated-claude-settings`: leave excluded, or cherry-pick specific personal skills (for example `eli5`, `my-writing-style`, `home-vault`, `tailor-resume`, `interview-prep`) into `packages/agents-gemini/.gemini/config/skills/` and promote any needed rules out of `claude-global.md`?
   - `~/.agents/skills/` (`find-skills`, `herdr`): include in dotfiles or leave managed by their installers?
4. **Sidecar automations strategy**:
   - Which of the 7 sidecars belong in dotfiles?
   - Recommended split: sync portable ones (`portfolio-pr-check`, plus `weekly-content-ideas` and `monthly-subscription-check` once `osascript` is made optional/cross-platform); keep `screenpipe-summary-macbook` host-local (or rename/parameterize per host); sanitize `/Users/jeremyspofford/...` and `osascript` out of `morning-standup-prep`, `resume-monthly-review`, and `timecard-summary` if you want those synced.
   - Separately, confirm whether `AI/rules/AGENT-HELP.md` in Obsidian should be updated to reflect the 6 enabled sidecars on this Mac.
5. **Default Windows support scope**:
   - Earlier `L0-4` included native Windows (PowerShell). Today's request specifies macOS and Linux. Confirm whether `packages/` only needs to test macOS and Linux (plus WSL as Linux) for now, or if native Windows PowerShell support must stay in CI.
