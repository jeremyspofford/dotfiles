# Gaps

The first inventory covered the Dell only. Everything here is pending work.

| Where | Gap |
|---|---|
| Mac (`Jeremys-MacBook-Pro.local`) | Reachable over SSH; names listed, contents not inventoried. Has files the Dell lacks: `.config/nvim`, `.tmux.conf`, `.config/git/identities`, `.gitconfig-{arialabs,teradyne,vividcloud}`, `.gitignore_global` |
| mini-PC (`mini-pc`) | Reachable over SSH; names listed, contents not inventoried. Has COSMIC desktop config the Dell lacks |
| Dell, native Windows | chezmoi is not installed there and SSH refuses connections. No PowerShell profile exists. Windows Terminal settings exist but mix preferences with generated profile IDs, so they are not managed yet |
| Dell, other WSL instances | VividCloud and AlertVenture not inventoried |
| Dell, Neovim and others | Contents lost with the old repository; see [DELL-XPS-8950.md](DELL-XPS-8950.md) |
