# State

Updated 2026-12-17.

| Milestone | Merged | Verified live on a machine |
|---|---|---|
| Spec docs | PR 1 | n/a |
| CI and release pipeline | PR 2 | n/a; first release published by it |
| chezmoi scaffold | PR 3 | yes, WSL Ubuntu 26.04: applied and verified with no version manager on `PATH` |
| Release 0.0.1 | PR 6 | yes, `chezmoi update` to it is clean |
| Mac AI agent inventory and sync proposal | PR 8 | yes, inventoried `Jeremys-MacBook-Pro.local` (read-only) |
| Plain `packages/` layout, PowerShell package, multi-manager CI | PR 9 | not yet verified live on a machine (verified in CI throwaway homes) |
| AI-agent-agnostic packages split to `jeremyspofford/agent-configs` + onboarding skills | PR 12 | not yet verified live on a machine (verified in CI throwaway homes) |
| Plain declarative `manifests/` (`Brewfile`, `mise.toml` from Mac) | in progress | inventoried from `Jeremys-MacBook-Pro.local` |

Layer 0 is now a modular 2-repo split (`dotfiles` + `agent-configs`), with Layer 1 (`fleet`) designed to compose any combination of them plus optional private overlays. Layer 1 has not been started.

- Next: verify live on Mac with GNU Stow, inventory Linux (`apt.txt`) and Windows (`winget.json`) hosts ([gaps](docs/inventory/GAPS.md)), and sync Obsidian `AI/rules/AGENT-HELP.md`.
- Blocked on: nothing. Remaining [open questions](docs/spec/open-questions.md) await the owner.
