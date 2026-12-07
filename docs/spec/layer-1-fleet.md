# Layer 1: Fleet (recorded, not being built)

Fleet code does not belong in this repository.

- **L1-1** Fleet core is tiny: git sync, dotfiles apply, machine registry.
- **L1-2** Tool backends are pluggable per machine or profile. The default is `none`: Fleet
  adopts and reports what is installed, and installs and pins nothing unless a backend is
  chosen. Mise, asdf, Homebrew and winget are options. No backend is the default or a hard
  dependency.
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
