# dotfiles

Plain personal dotfiles organized as opt-in packages under `packages/`. Zero manager
logic, zero templates, no manager lock-in. Works on macOS, Linux, WSL, and native
Windows (PowerShell) with GNU Stow, plain copy (`rsync` / `robocopy`), or chezmoi.

Part of a modular 3-repo suite:
- **jeremyspofford/dotfiles** (this repo): shell, PowerShell, Git, and Starship dotfiles
- [jeremyspofford/agent-configs](https://github.com/jeremyspofford/agent-configs): AI-agent-agnostic rules, personal skills, thin per-agent adapters, portable sidecars, and Obsidian vault starter
- `fleet` (future Layer 1 orchestrator): manages any combination of `dotfiles`, `agent-configs`, and private overlays across machines

## Interactive setup with an AI agent

This repository includes an onboarding skill at
[.agents/skills/dotfiles-setup/SKILL.md](.agents/skills/dotfiles-setup/SKILL.md).
Clone the repo and give any AI coding agent this prompt:

```text
Read .agents/skills/dotfiles-setup/SKILL.md in this repo and walk me through setting up and customizing my dotfiles.
```

## Packages

| Package | Target platforms | Contents |
|---|---|---|
| `packages/shell` | macOS, Linux, WSL | `.zshrc`, `.zshenv`, `.zprofile`, `.bashrc`, `.bash_profile`, `.commonrc`, `.aliases`, `.config/dotfiles/` |
| `packages/powershell` | Native Windows | `Documents/PowerShell/Microsoft.PowerShell_profile.ps1` and Windows PowerShell 5.1 loader |
| `packages/git` | All | `.config/git/config`, `.config/git/ignore` |
| `packages/starship` | All | `.config/starship.toml` |
| `packages/nvim` | All (opt-in) | `.config/nvim/init.lua` (omit if you use LazyVim, kickstart.nvim, or your own Neovim repo) |
| `packages/tmux` | macOS, Linux, WSL (opt-in) | `.tmux.conf` (omit if you keep a different tmux config) |
| `packages/herdr` | macOS, Linux, WSL (opt-in) | `.config/herdr/config.toml` |
| `packages/mise` | All (opt-in) | `.config/mise/config.toml` (shared `mise` tool pins; `dotfiles` apply never requires `mise` on `PATH`) |

## Manual install (macOS and Linux/WSL)

Clone once and choose the packages for this machine:

```bash
mkdir -p ~/workspace
git clone git@github.com:jeremyspofford/dotfiles.git ~/workspace/dotfiles
PKGS="shell git starship"          # optional: nvim tmux herdr mise
```

### Option 1: GNU Stow

```bash
stow --no-folding -n -v -d ~/workspace/dotfiles/packages -t "$HOME" $PKGS   # preview
stow --no-folding -v -d ~/workspace/dotfiles/packages -t "$HOME" $PKGS      # apply
```

### Option 2: Plain copy (`rsync`, no manager installed)

```bash
for pkg in $PKGS; do rsync -aiO --dry-run ~/workspace/dotfiles/packages/"$pkg"/ "$HOME"/; done
for pkg in $PKGS; do rsync -aiO ~/workspace/dotfiles/packages/"$pkg"/ "$HOME"/; done
```

### Option 3: chezmoi

```bash
chezmoi init
tmp=$(mktemp -d)
for pkg in $PKGS; do
  COPYFILE_DISABLE=1 tar -C ~/workspace/dotfiles/packages/"$pkg" -cf "$tmp/$pkg.tar" .
  chezmoi import --destination "$HOME" "$tmp/$pkg.tar"
done
rm -rf "$tmp"
chezmoi diff
chezmoi apply
```

## Manual install (native Windows PowerShell)

```powershell
New-Item -ItemType Directory -Force "$HOME\workspace" | Out-Null
git clone git@github.com:jeremyspofford/dotfiles.git "$HOME\workspace\dotfiles"
$Pkgs = @("powershell", "git", "starship")
foreach ($pkg in $Pkgs) { robocopy "$HOME\workspace\dotfiles\packages\$pkg" "$HOME" /E /NJH /NJS }
```

See [docs/proposals/ai-agent-config-sync.md](docs/proposals/ai-agent-config-sync.md) for
full update, drift, and Windows `chezmoi` steps.

## Daily update across repos (one-liner)

If you use `dotfiles`, `agent-configs`, and optional `agent-configs-private` together, pull and re-apply them in one command.

On macOS, Linux, or WSL (GNU Stow):

```bash
for r in dotfiles agent-configs agent-configs-private; do if [ -d "$HOME/workspace/$r/.git" ]; then git -C "$HOME/workspace/$r" pull --ff-only || exit 1; fi; done && stow --no-folding --restow -d ~/workspace/dotfiles/packages -t "$HOME" shell git starship nvim tmux herdr mise && stow --no-folding --restow -d ~/workspace/agent-configs/packages -t "$HOME" agents agents-gemini agents-claude && if [ -f ~/workspace/agent-configs-private/scripts/apply-templates.py ]; then python3 ~/workspace/agent-configs-private/scripts/apply-templates.py; fi
```

Drop `nvim`, `tmux`, `herdr`, or `mise` from the `stow --restow` list on hosts where you skipped those packages, and append any chosen `catalog/skills/`, `catalog/rules/`, or `catalog/sidecars/` items if you sync them too.

On native Windows PowerShell:

```powershell
foreach ($r in @("dotfiles", "agent-configs", "agent-configs-private")) { $p = "$HOME\workspace\$r"; if (Test-Path "$p\.git") { git -C $p pull --ff-only } }; if (Test-Path "$HOME\workspace\agent-configs-private\scripts\apply-templates.py") { python "$HOME\workspace\agent-configs-private\scripts\apply-templates.py" }
```

## Uninstall / remove a package

- **GNU Stow:** `stow -D -v -d ~/workspace/dotfiles/packages -t "$HOME" <pkg>` (removes only that package's symlinks; sibling packages and local files stay untouched).
- **Plain copy (`rsync` / `robocopy`):** remove the copied target files from `$HOME` manually (copy mode is additive until Fleet tracks hashes).
- **chezmoi:** `chezmoi destroy <target-path>` (or `chezmoi forget <target-path>` to stop managing while keeping the file).

## App manifests (optional, standalone)

Plain native manifests live under [manifests/](manifests/README.md) (`Brewfile`, `apt.txt`),
inventoried from real machines. `mise` tool configuration lives in the opt-in
`packages/mise` package above. Dotfiles apply never installs tools automatically.

```bash
brew bundle --file ~/workspace/dotfiles/manifests/Brewfile
```

## Machine-only settings

These files are read if they exist and are never changed by this repository.

| File | For |
|---|---|
| `~/.gitconfig` | Git identity and credentials (see [docs/examples/gitconfig.example](docs/examples/gitconfig.example)) |
| `~/.zshrc.local`, `~/.bashrc.local`, `~/.commonrc.local`, `~/.aliases.local` | POSIX shell overrides |
| `~/Documents/PowerShell/Microsoft.PowerShell_profile.local.ps1` | PowerShell overrides |
| `~/.config/dotfiles/domain` | One word: `personal`, `work`, or `client`. Loads `~/.config/dotfiles/aliases/<word>.zsh` |

## More

- [Specification](docs/spec/README.md)
- [State](STATE.md) and [known gaps](docs/inventory/GAPS.md)
- Tests: `python3 -m unittest discover -s tests -v`, `bash tests/apply.sh` (POSIX), and `pwsh -NoProfile -File tests/apply.ps1` (Windows). Apply tests use throwaway homes.
