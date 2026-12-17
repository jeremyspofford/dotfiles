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
| AI-agent-agnostic `packages/agents*` packages | in progress | not yet verified live on a machine (verified in CI throwaway homes) |

Layer 0 uses plain `packages/<topic>/` with zero manager lock-in and opt-in AI-agent-agnostic config. Layer 1 (Fleet) has not been started.

- Next: add plain declarative `manifests/` (PR 3), verify live on Mac/Dell/mini-PC ([gaps](docs/inventory/GAPS.md)), and sync Obsidian `AI/rules/AGENT-HELP.md`.
- Blocked on: nothing. Remaining [open questions](docs/spec/open-questions.md) await the owner.
