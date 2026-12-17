# Declarative App Manifests

Plain, native package manifests inventoried from real machines (`L0-7`, `L0-9`).
Dotfiles apply never runs these manifests automatically (`L0-6`); run them manually
on a new machine or let Fleet's optional pluggable backends (`L1-2`) consume them later.

## Available manifests

| File | Native tool | Source host | Standalone usage |
|---|---|---|---|
| `manifests/Brewfile` | Homebrew (`macOS` / Linuxbrew) | `Jeremys-MacBook-Pro.local` (2026-12-17) | `brew bundle --file manifests/Brewfile` |
| `manifests/apt.txt` | APT (`Debian` / `Ubuntu` / `Pop!_OS` / `WSL`) | `mini-pc` (2026-12-17) | `grep -vE '^\s*(#\|$)' manifests/apt.txt \| xargs -r sudo apt-get install -y` |

## Cross-platform tool versions (`mise`)

`mise` configuration lives in the opt-in package [packages/mise/.config/mise/config.toml](../packages/mise/.config/mise/config.toml) so `mise use -g` updates the tracked file directly across machines. Dotfiles apply still never requires or invokes `mise` (`L0-6`).

## Pending host inventories (`L0-7`)

`manifests/winget.json` (native Windows) is intentionally omitted until Dell Windows is
inventoried.
