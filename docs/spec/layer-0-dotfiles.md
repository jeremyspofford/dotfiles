# Layer 0: dotfiles

## Rulings

- **L0-1** Dotfiles is a standalone chezmoi scaffold. It works alone with plain chezmoi.
- **L0-2** Fleet (Layer 1) consumes dotfiles one-way. Dotfiles never depends on Fleet.
- **L0-3** It can be incorporated by Nova later. It never depends on Nova.
- **L0-4** It works on macOS, Linux, Windows (PowerShell) and Windows WSL.
- **L0-5** No telemetry, ever.
- **L0-6** It applies cleanly with no version manager installed. Mise is an option, never the
  default and never a hard dependency.
- **L0-7** Content comes from config files that exist on a real machine. Configs that cannot
  be inventoried are listed as gaps, never invented.
- **L0-8** Agent configs are optional and docs-only for now: one optional `agents` table in the
  content manifest. Agents are off on the Mac for now.

## Builder choice: what "applies cleanly" means

1. `chezmoi init` then `chezmoi apply` exit 0 without prompting when run non-interactively.
2. `chezmoi verify` exits 0, and a second apply changes nothing.
3. Interactive Bash and Zsh start with no error output, where those shells are managed.
4. All of the above hold with no version manager on `PATH`.

## Builder choices: design

These follow from the rulings and can be changed without one.

- Files that other tools rewrite are not managed whole. Shared Git defaults live in
  `~/.config/git/config`; `~/.gitconfig` is created once if missing, then belongs to the
  machine. This stops `gh` and Git Credential Manager from causing permanent drift.
- Machine-only settings go in unmanaged `*.local` files.
- Dotfiles installs and pins no tools.
- Dotfiles does not manage `~/.ssh`. The ruling binds Fleet only; this is the cautious default.
- POSIX shell files are not applied on native Windows.
- No secrets are stored. `~/.secrets` is read if the owner has one, and is not managed.
  This is not a choice of secrets backend, which is an open question.
