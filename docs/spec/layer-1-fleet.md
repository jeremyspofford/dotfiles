# Layer 1: Fleet (recorded, not being built)

Fleet code does not belong in this repository.

- **L1-1** Fleet core is tiny: git sync, dotfiles apply, machine registry.
- **L1-2** (clarified 2026-12-17) Tool backends are pluggable per machine or profile. The default
  is `none`: Fleet adopts and reports what is installed, and installs and pins nothing unless a
  backend is chosen. Mise, asdf, Homebrew, apt, and winget are options. No backend is the default
  or a hard dependency. Backends consume plain declarative manifests (`manifests/`) via a 4-verb
  contract (`detect`, `adopt`, `apply`, `drift`).
- **L1-3** `fleet tools adopt` records the in-use installed version and never overwrites a
  recorded one.
- **L1-4** Machines are listed by actual hostname.
- **L1-5** SSH config is for targeting only. Fleet reads and tests it, never edits it.
- **L1-6** `fleet update --all` exists.
- **L1-7** Command names have singular and plural forms. Help shows only the canonical form.
- **L1-8** Permanent fixes, not ad-hoc workarounds.
- **L1-9** No telemetry, ever.
- **L1-10** Works on macOS, Linux, Windows (PowerShell) and Windows WSL.
- **L1-11** Nova can incorporate Fleet later. Fleet never depends on Nova.
- **L1-12** WSL instances Fleet creates are named `<machine>-<distro>-<scope>`, for example
  `dell-ubuntu-26.04-alertventure`. Sibling-WSL support is a later Layer 1 run.
- **L1-13** (added 2026-12-17) Dotfiles manager backends are pluggable (`chezmoi`, `stow`,
  `copy`/`none`, and `other`) via a 4-verb contract (`detect`, `apply`, `update`, `drift`) with
  a normalized JSON drift schema and standard exit codes (`0` clean, `1` error, `2` drift). See
  [docs/proposals/ai-agent-config-sync.md](../proposals/ai-agent-config-sync.md).
- **L1-14** (added 2026-12-17) Suite composition and Fleet onboarding skill contract:
  Fleet accepts optional repository references in `~/.config/fleet/config.toml` for `dotfiles`,
  `agent-configs`, and any private overlay repo (a user's own repos, forks of ours, or omitted).
  Fleet ships a suite onboarding skill at `.agents/skills/fleet-setup/SKILL.md` (linked from
  Fleet's `README.md`) that sets up Fleet, connects whichever optional repos the user chooses,
  detects their dotfiles manager, and delegates repo-specific customization to each connected
  repo's own `.agents/skills/<repo>-setup/SKILL.md`.
- **L1-15** (ruled 2026-12-24 by Jeremy) Fleet is implemented in Go.
- **L1-16** (ruled 2026-12-24 by Jeremy) Update behaviour is a user setting, per machine or per
  profile. Each setting is `auto` (auto-apply: a change is pulled and applied) or `manual` (the
  change is pulled and the owner applies it). Jeremy's machines lean `auto`. Both modes take the
  pre-apply snapshot in `L1-17`.
- **L1-17** (ruled 2026-12-24 by Jeremy) Pre-apply backups are on. A snapshot is taken before
  every apply, and rollback exists.
- **L1-18** (ruled 2026-12-24 by Jeremy) Sync transport is any git remote. GitHub is the default
  example in the docs. Self-hosted git and plain SSH remotes are supported equally. Fleet and the
  dotfiles system stay provider-agnostic and never depend on GitHub.
