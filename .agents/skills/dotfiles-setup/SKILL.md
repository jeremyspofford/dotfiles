---
name: dotfiles-setup
description: Interactive onboarding and customization guide for jeremyspofford/dotfiles. Use when a user asks to set up, onboard, customize, or apply shell, PowerShell, Git, or Starship dotfiles from this repository.
---

# Dotfiles Interactive Setup

Guide the user through setting up and customizing this repository on their machine. Ask one focused step at a time, preview every write before touching `$HOME`, never commit secrets or personal credentials, and never overwrite existing files silently.

## Step 1: Gather preferences (ask interactively)

Ask the user:

1. **Operating system and target packages**:
   - Detect OS (`macOS`, `Linux`, `WSL`, or `Windows`).
   - Recommend the base platform package set:
     - macOS / Linux / WSL: `shell`, `git`, `starship`
     - Native Windows: `powershell`, `git`, `starship`
   - Also offer optional tool packages (`nvim`, `tmux`, `herdr`, `mise`) and ask per tool whether the user wants:
     - This repository's package (`packages/nvim`, `packages/tmux`, `packages/herdr`, `packages/mise`)
     - To keep their existing local config
     - To skip it and use another setup (such as `kickstart.nvim`, `LazyVim`, or their own repo)
   - Confirm the final list of packages they want.
2. **Dotfiles manager**:
   - `GNU Stow` (`stow --no-folding`, macOS/Linux/WSL)
   - `Plain copy` (`rsync -aO` on POSIX, `robocopy` on Windows; zero extra tools)
   - `chezmoi` (`COPYFILE_DISABLE=1 tar` + `chezmoi import`)
   - `Fleet` (if installed on the machine)
3. **Machine-local identity and overrides**:
   - Ask for Git `user.name` and `user.email` (only if `~/.gitconfig` does not already set them). Write these ONLY to machine-local `~/.gitconfig`, never into this repository.
   - Ask if they want a shell domain file at `~/.config/dotfiles/domain` (`personal`, `work`, or `client`, optional).
4. **Companion AI agent configs**:
   - Ask if they also want AI-agent-agnostic rules, skills, adapters, and an Obsidian vault setup. If yes, point them to sibling repository `jeremyspofford/agent-configs` and its `.agents/skills/agent-configs-setup/SKILL.md` skill.

## Step 2: Backup, preview, and apply

1. Check if target files (such as `~/.zshrc`, `~/.bashrc`, `~/.config/git/config`, `~/.config/starship.toml`, or `~/Documents/PowerShell/Microsoft.PowerShell_profile.ps1`) already exist as regular files. Offer to back them up (for example `.bak-YYYY-MM-DD`) before applying.
2. Never overwrite or manage `~/.gitconfig`, `~/.ssh/*`, `~/.secrets`, or `*.local` override files.
3. Run a dry-run preview first:
   - **GNU Stow**: `stow --no-folding -n -v -d <repo>/packages -t "$HOME" <pkgs...>`
   - **Plain copy (POSIX)**: `for pkg in <pkgs>; do rsync -aiO --dry-run <repo>/packages/"$pkg"/ "$HOME"/; done`
   - **Plain copy (Windows)**: `foreach ($pkg in $Pkgs) { robocopy "<repo>\packages\$pkg" "$HOME" /E /L /NJH /NJS }`
   - **chezmoi**: `COPYFILE_DISABLE=1 tar` + `chezmoi import --destination "$HOME"` + `chezmoi diff`
4. Ask for confirmation on the preview, then run the apply command.
5. If Git identity was provided and `~/.gitconfig` had no `[user]` section, run:
   ```bash
   git config --global user.name "<name>"
   git config --global user.email "<email>"
   ```

## Step 3: Verify and report

1. Verify `git config pull.ff` returns `only` and `git config --global user.name` preserves the machine-local name.
2. On macOS/Linux/WSL, verify interactive shell startup succeeds cleanly. On Windows, verify PowerShell profiles parse cleanly.
3. Note how to update later (`git pull --ff-only` plus re-applying with their chosen manager, or `fleet update` when using Fleet).
