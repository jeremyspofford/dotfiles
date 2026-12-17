# Gaps

Updated 2026-12-17.

| Where | Status / Gap |
|---|---|
| Mac (`Jeremys-MacBook-Pro.local`) | **Inventoried and verified live (2026-12-17):** `dotfiles`, `agent-configs`, and `agent-configs-private` stowed via GNU Stow (`--no-folding`); `manifests/Brewfile` and `manifests/mise.toml` recorded. Old `.config/nvim`, `.tmux.conf`, `.config/git/identities` remain historical items not yet migrated. |
| mini-PC (`mini-pc`) | **Shell, Git, Starship, and AI agent configs inventoried and verified live (2026-12-17):** GNU Stow (`--no-folding`) applied for `dotfiles` + `agent-configs`; `manifests/apt.txt` recorded in [MINI-PC.md](MINI-PC.md). COSMIC desktop config remains uninventoried. |
| Dell, native Windows (`winget`) | Pending (#16): SSH refused earlier and `dell-wsl` was unreachable on 2026-12-17; `packages/powershell/` and `manifests/winget.json` await live verification on Dell. |
| Dell, WSL instances | Original `DELL-XPS-8950.md` verified `0.0.1` on main WSL Ubuntu 26.04; VividCloud and AlertVenture WSL instances and migration to plain `packages/` await #16. |
| Dell, Neovim and others | Contents lost with the old repository; see [DELL-XPS-8950.md](DELL-XPS-8950.md). |
