# Inventory: DELL-XPS-8950

Taken 2026-12-06 from WSL Ubuntu 26.04. Other WSL instances present and not inventoried:
VividCloud, AlertVenture.

## Becomes managed content

| File in `$HOME` | Notes |
|---|---|
| `.zshrc` `.zshenv` `.zprofile` `.bashrc` `.bash_profile` | |
| `.commonrc` `.aliases` | Shared by Bash and Zsh |
| `.config/dotfiles/{platform,interactive,domain}.zsh` | |
| `.config/dotfiles/aliases/core.zsh` | Minus the old Fleet alias |
| `.config/starship.toml` | |
| `.config/git/ignore` | |
| `.gitconfig` | Shared defaults move to `.config/git/config` |

## Present, deliberately not managed

| File | Why |
|---|---|
| `.ssh/*` | Not managed by choice; contains private keys |
| `.secrets` | Holds no values today; secrets backend is open (Q1) |
| `*.local` | Machine-only by design |
| `.config/git/local.gitconfig`, `.config/dotfiles/domain` | Machine-only values |
| `.config/dotfiles/aliases/{personal,work,client}.zsh` | Placeholder examples |
| `.config/mise/*` | Tool versions are not Layer 0's business (L0-6) |
| `.config/{gh,herdr,moshi,uv}` | Written by their own tools |
| `.config/systemd/user/*` | Services owned by other projects |
| `.profile`, `.bash_logout` | Stock Ubuntu |
| `.claude`, `.codex`, `.gemini`, `.cursor`, `.copilot` | Agents are docs-only (L0-8) |
| `.aws`, `.azure`, `.kube`, `.docker` | Credentials and cloud state |
| Windows `.wslconfig`, `.gitconfig` | Host-specific |

## Lost with the old repository

These are dangling links into the deleted checkout. Their contents are gone from this machine.

`.config/nvim`, `.config/opencode`, `.agents` (and most of `.claude/skills`),
`.gitignore_global`, `.gitconfig-arialabs`, `.ssh/config.bak`, and four entries in `~/bin`.
