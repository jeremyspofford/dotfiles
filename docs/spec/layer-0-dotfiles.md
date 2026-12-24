# Layer 0: dotfiles

## Rulings

- **L0-1** (revised 2026-12-17) Dotfiles are plain files organized as opt-in topic packages under
  `packages/<topic>/` with literal home-relative paths and zero manager logic (no `dot_` prefixes,
  no `.chezmoi*` control files, no `.tmpl` templates, no Stow scripts). It works with GNU Stow,
  plain copy (`rsync` or `robocopy`), chezmoi, or Fleet with no manager lock-in.
- **L0-2** Fleet (Layer 1) consumes dotfiles one-way. Dotfiles never depends on Fleet.
- **L0-3** It can be incorporated by Nova later. It never depends on Nova.
- **L0-4** It works on macOS, Linux, Windows WSL, and native Windows (PowerShell via the opt-in
  `packages/powershell/` package).
- **L0-5** No telemetry, ever.
- **L0-6** It applies cleanly with no version manager installed. Mise is an option, never the
  default and never a hard dependency.
- **L0-7** Content comes from config files that exist on a real machine. Configs that cannot
  be inventoried are listed as gaps, never invented.
- **L0-8** (revised 2026-12-17) AI agent configs live in sibling Layer 0 repository
  `jeremyspofford/agent-configs`, using the same plain `packages/<topic>/` layout (zero manager
  lock-in) plus an optional `templates/obsidian-vault/` starter and interactive setup skill.
  Keeping `dotfiles` and `agent-configs` separate lets users adopt either independently or
  compose both through Fleet.
- **L0-9** (added 2026-12-17) Plain declarative app manifests may live under `manifests/` as
  standard native files (`Brewfile`, `winget.json`, `apt.txt`, `mise.toml`), usable standalone
  or via Fleet pluggable backends. Dotfiles apply never installs or pins applications.
- **L0-10** (added 2026-12-17) Each repository in the suite ships its own interactive AI
  onboarding skill at `.agents/skills/<repo>-setup/SKILL.md` (linked from `README.md`) so any
  AI coding agent can walk a user through customizing and applying that repo standalone.
- **L0-11** (ruled 2026-12-24 by Jeremy) Secrets backend is a combination, chosen per secret.
  Each secret is either a 1Password reference (read with `op` when the vault is unlocked) or a
  `~/.secrets` file (mode `0600`, owned by the user, sourced by the shell, never committed).
  Secret values never enter any repo.

## Builder choice: what "applies cleanly" means

1. Every supported apply mode (`rsync`, `stow --no-folding`, and `chezmoi import` on POSIX;
   `robocopy` and `chezmoi import` on native Windows) exits 0 non-interactively in a throwaway
   home, and a second apply changes nothing.
2. Interactive Bash and Zsh start with no error output on POSIX; PowerShell profiles parse and
   source cleanly on Windows.
3. Existing `~/.gitconfig`, `~/.ssh`, and unmanaged files in shared directories (such as
   `~/.config/`) are never overwritten or folded into the repository.
4. All of the above hold with no version manager on `PATH`.

## Builder choices: design

These follow from the rulings and can be changed without one.

- Files that other tools rewrite are not managed whole. Shared Git defaults live in
  `~/.config/git/config`; `~/.gitconfig` belongs to the machine. This stops `gh` and Git
  Credential Manager from causing permanent drift.
- Machine-only settings go in unmanaged `*.local` files (and `Microsoft.PowerShell_profile.local.ps1`
  on Windows).
- Dotfiles installs and pins no tools.
- Dotfiles does not manage `~/.ssh`. The ruling binds Fleet only; this is the cautious default.
- POSIX shell files live in `packages/shell/`; Windows PowerShell files live in
  `packages/powershell/`. Each platform applies only its own package.
- No secrets are stored. `~/.secrets` is read if the owner has one, and is not managed.
  The secrets backend is ruled in `L0-11`.
