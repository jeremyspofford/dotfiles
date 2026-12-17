# Gaps

Updated 2026-12-17.

| Where | Status / Gap |
|---|---|
| Mac (`Jeremys-MacBook-Pro.local`) | **Inventoried and verified live (2026-12-17):** `dotfiles` (`shell`, `git`, `starship`, `nvim`, `tmux`, `herdr`), `agent-configs`, and `agent-configs-private` applied; `manifests/Brewfile` and `manifests/mise.toml` recorded. Old `.config/nvim/lua/` plugin specs, dangling `lazy-lock.json`, and `.config/git/identities` remain historical items not migrated. |
| mini-PC (`mini-pc`) | **Shell, Git, Starship, and AI agent configs inventoried and verified live (2026-12-17):** GNU Stow (`--no-folding`) applied for `dotfiles` + `agent-configs`; `manifests/apt.txt` recorded in [MINI-PC.md](MINI-PC.md). COSMIC desktop config remains uninventoried. |
| Dell, native Windows (`winget`) | Pending (#16): SSH refused earlier and `dell-wsl` was unreachable on 2026-12-17; `packages/powershell/` and `manifests/winget.json` await live verification on Dell. |
| Dell, WSL instances | Original `DELL-XPS-8950.md` verified `0.0.1` on main WSL Ubuntu 26.04; VividCloud and AlertVenture WSL instances and migration to plain `packages/` await #16. |
| Dell, Neovim and others | Contents lost with the old repository; see [DELL-XPS-8950.md](DELL-XPS-8950.md). |
