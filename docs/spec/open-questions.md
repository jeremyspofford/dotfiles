# Open questions

Status of open items: **awaiting owner ruling**. Proposed 2026-12-06, updated 2026-12-17. Do not implement open items.

| # | Question | Status / Options |
|---|---|---|
| Q1 | Secrets backend | Open: none / age / 1Password / Bitwarden-Vaultwarden / sops |
| Q2 | System package manager | Open (pluggable per machine via `manifests/` + Fleet `L1-2`) |
| Q3 | Sync transport | Open: GitHub / GitLab / self-hosted / plain SSH / local-only |
| Q4 | Dotfiles engine alternative to chezmoi | **Settled 2026-12-17 (`L0-1`, `L1-13`)**: plain `packages/<topic>/` repo with zero manager lock-in; works with Stow, plain copy, chezmoi, and Fleet |
| Q5 | Update behaviour | Open: manual / check-and-notify / auto-apply |
| Q6 | Pre-apply backups | Open: on / off |
| Q7 | The TUI question | Open: wording not recorded here |
| Q8-Q20 | The 13 agent-module questions | Partially settled 2026-12-17 (`L0-8`: AI-agent-agnostic `packages/agents/` + thin adapters); remaining wording not recorded here |

The wording of Q7 and remaining items in Q8-Q20 was not supplied to this builder and has not been guessed.
