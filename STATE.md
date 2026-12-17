# State

Updated 2026-12-17.

| Milestone | Merged | Verified live on a machine |
|---|---|---|
| Spec docs | PR 1 | n/a |
| CI and release pipeline | PR 2 | n/a; first release published by it |
| chezmoi scaffold | PR 3 | yes, WSL Ubuntu 26.04: applied and verified with no version manager on `PATH` |
| Release 0.0.1 | PR 6 | yes, `chezmoi update` to it is clean |
| Mac AI agent inventory and sync proposal | PR 8 | yes, inventoried `Jeremys-MacBook-Pro.local` (read-only) |
| Plain `packages/` layout, PowerShell package, multi-manager CI | PR 9 | yes, `Jeremys-MacBook-Pro.local` and `mini-pc` (Pop!_OS 24.04) via GNU Stow (`--no-folding`); Dell pending |
| AI-agent-agnostic packages split to `jeremyspofford/agent-configs` + onboarding skills | PR 12 | yes, `Jeremys-MacBook-Pro.local` and `mini-pc` via GNU Stow (`--no-folding`) |
| Plain declarative `manifests/` (`Brewfile`, `apt.txt`) + opt-in `packages/mise` | PR 13+ | inventoried from `Jeremys-MacBook-Pro.local` and `mini-pc`; `packages/mise` stowed live |
| Opt-in `nvim`, `tmux`, `herdr` packages + multi-repo update snippet | PR 19 | verified live on Mac and `mini-pc` via GNU Stow (`--no-folding`) |

Layer 0 is a modular 2-repo split (`dotfiles` + `agent-configs`, plus optional `agent-configs-private` overlay), with Layer 1 (`fleet`) designed to compose any combination of them. Layer 1 has not been started.

- Next: live cutover and `winget.json` manifest inventory on Dell (WSL + native Windows PowerShell) (issue 16, [gaps](docs/inventory/GAPS.md)).
- Blocked on: nothing. Remaining [open questions](docs/spec/open-questions.md) await the owner.
