# Open questions

Status of open items: **awaiting owner ruling**. Proposed 2026-12-06, updated 2026-12-24. Do not implement open items.

| # | Question | Status / Options |
|---|---|---|
| Q1 | Secrets backend | **Closed 2026-12-24, ruled by Jeremy (`L0-11`)**: a combination, chosen per secret, of a 1Password reference or a `~/.secrets` file (mode `0600`, never committed). Values never enter any repo |
| Q2 | System package manager | Open (pluggable per machine via `manifests/` + Fleet `L1-2`) |
| Q3 | Sync transport | **Closed 2026-12-24, ruled by Jeremy (`L1-18`)**: any git remote. GitHub is the default example; self-hosted git and plain SSH are equally supported. Provider-agnostic |
| Q4 | Dotfiles engine alternative to chezmoi | **Settled 2026-12-17 (`L0-1`, `L1-13`)**: plain `packages/<topic>/` repo with zero manager lock-in; works with Stow, plain copy, chezmoi, and Fleet |
| Q5 | Update behaviour | **Closed 2026-12-24, ruled by Jeremy (`L1-16`)**: a user setting, `auto` (auto-apply) or `manual`, per machine or per profile. Jeremy's machines lean `auto` |
| Q6 | Pre-apply backups | **Closed 2026-12-24, ruled by Jeremy (`L1-17`)**: on. Snapshot before apply, rollback exists |
| Q7 | The TUI question | Open: wording not recorded here |
| Q8-Q20 | The 13 agent-module questions | Partially settled 2026-12-17 (`L0-8`: AI-agent-agnostic `packages/agents/` + thin adapters); remaining wording not recorded here |

The wording of Q7 and remaining items in Q8-Q20 was not supplied to this builder and has not been guessed.
