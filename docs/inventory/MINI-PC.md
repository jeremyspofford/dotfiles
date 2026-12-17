# Inventory: mini-pc

Taken 2026-12-17 on `mini-pc` (Pop!_OS 24.04 LTS, `x86_64`) over SSH.

## Verified live managed content (GNU Stow `--no-folding`)

| Source repo | Packages / items stowed | Notes |
|---|---|---|
| `jeremyspofford/dotfiles` | `shell`, `git`, `starship` | 14 symlinks; `zsh -ic` and `bash -ic` clean; `pull.ff` resolves from `~/.config/git/config` |
| `jeremyspofford/agent-configs` | `agents`, `agents-gemini`, `agents-claude` + all 5 `catalog/skills/` (`eli5`, `home-vault`, `interview-prep`, `my-writing-style`, `tailor-resume`) | 8 symlinks |

Previous regular dotfiles were backed up to `~/.local/state/dotfiles-backup-2026-12-17/`.

## Installed tools and manifests

- **System CLI/dev packages:** `build-essential`, `curl`, `fd-find`, `gh`, `git`, `git-delta`, `jq`, `neovim`, `python3-pip`, `ripgrep`, `stow`, `tmux`, `wget`, `zsh`, `zsh-autosuggestions` (recorded in [manifests/apt.txt](../../manifests/apt.txt)), plus vendor-repo packages (`1password`, `brave-browser`, `cloudflared`, `code`, `docker-ce`, `docker-ce-cli`, `docker-compose-plugin`, `google-chrome-stable`, `tailscale`) and Flatpaks (`io.mrarm.mcpelauncher`, `org.telegram.desktop`).
- **`mise` pins (`~/.config/mise/config.toml`):** `ripgrep = "15.1.0"`, `bat = "0.26.1"`, `jq = "1.8.1"`, `eza = "0.23.4"`, `shellcheck = "0.11.0"`.

## Present, deliberately not managed

| File | Why |
|---|---|
| `~/.gitconfig` | Trimmed to machine-local `[merge] conflictStyle = zdiff3` + `[include] path = ~/.config/git/local.gitconfig` |
| `~/.config/git/local.gitconfig` | Machine-only Git identity |
| `~/.config/dotfiles/domain` and `aliases/{personal,work,client}.zsh` | Machine-only domain selector and local aliases |
| `~/.claude/settings.json`, `~/.claude/.credentials.json`, `~/.claude/projects/`, etc. | Local agent credentials, settings, sessions, caches |
| COSMIC desktop config | Desktop environment config; still pending review in [GAPS.md](GAPS.md) |
