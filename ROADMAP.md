# Roadmap

Written 2026-12-24 from the spec in `docs/spec/` and the proposal in `docs/proposals/`.
This is a plan. Nothing here has been run on a machine yet. Rulings in the spec are settled.
Open questions are not implemented; they wait for an owner decision.

## Where things stand

| Item | State (2026-12-24) |
|---|---|
| `main` | `d5cbc8b`, the plain `packages/<topic>/` layout with no manager logic |
| Packages on `main` | `shell`, `git`, `starship`, `powershell`, `nvim`, `tmux`, `herdr`, `mise` |
| `packages/agents` | Not here. AI agent configs moved to `jeremyspofford/agent-configs` (`L0-8`) |
| Mac and `mini-pc` | Applied from `main` with GNU Stow (`--no-folding`), verified live |
| Dell, main WSL instance | Stale clone of the Dec 6 chezmoi scaffold (v0.0.1). It has no `packages/` directory |
| Dell symlinks | The Dec 6 inventory records the `~/.agents` and work Git identity links as dangling into the deleted checkout. The owner reports they point into `packages/` on the Dell. Phase 1 step 1.1 settles which is true |
| GitHub description | Already reads "Personal dotfiles: plain files in packages/<topic>/ layout, applied with GNU Stow" |

Rulings that bind this plan: `L0-1` (plain packages, zero manager lock-in), `L0-2` (Fleet
consumes dotfiles one way), `L0-6` (no version manager required), `L0-7` (no invented
configs), `R-3` (1.0.0 only when the owner declares it), `O-5` and `O-6` (update `STATE.md`
at each milestone; keep "merged" and "verified live" apart).

---

## Phase 1: Migrate the Dell to the current packages generation

Goal: the Dell's main WSL Ubuntu instance applies `packages/` from `main` with GNU Stow, with
no dead links, no chezmoi-written files left in conflict, and a backup and rollback path.

Out of scope for phase 1: native Windows PowerShell and the other WSL instances on the Dell
(see phase 3). No open question is implemented here.

### Preconditions

- [ ] P1. The Dell is reachable and the main WSL Ubuntu instance is up. `GAPS.md` records it
  unreachable on 2026-12-17, so check first.
- [ ] P2. Owner has made decisions D1 to D4 below.
- [ ] P3. GNU Stow is installed in that WSL instance (`stow --version`). Dotfiles does not
  need Stow; it is only the apply tool chosen for this machine. If it is missing, install it
  with `apt` after owner approval.
- [ ] P4. Mac and `mini-pc` stay on the current layout, so they can be compared against as a
  known-good reference.

### Decisions the owner must make before step 1.1

| # | Decision | Options | Recommendation |
|---|---|---|---|
| D1 | Which packages the Dell gets | `shell git starship`, or also `nvim tmux herdr mise` | `shell git starship` first. Add others later; the Dell's `.config/nvim` was lost with the old repo, so decide on nvim deliberately |
| D2 | What to do with `~/.agents` | (a) leave unmanaged for now; (b) re-point at `agent-configs` in a separate step | (a). Agent rules and skills belong to `agent-configs`, not this repo, so this migration must not point `~/.agents` into `dotfiles` |
| D3 | What to do with the work Git identity link | (a) keep the path as a machine-only file, not in any repo; (b) drop it | (a). No package here provides it, and it holds machine-only identity. Restore its content by hand from the owner's own record, never from the repo |
| D4 | What to do with chezmoi on the Dell | (a) retire it: stop applying, keep its source for rollback; (b) uninstall now | (a), for 14 days after phase 1 verifies, then ask again |

### Steps

Work in order. Each step ends with a check. Stop and report if a check fails.

**1. Inventory (read only, no changes)**

- [ ] 1.1 Record the stale clone state:
  `git -C ~/workspace/dotfiles log -1 --format=%H`, `ls -la ~/workspace/dotfiles`.
- [ ] 1.2 Record chezmoi state, if installed: `chezmoi source-path` and `chezmoi managed`.
- [ ] 1.3 List every symlink under `$HOME` that points into a dotfiles path:
  `find "$HOME" -maxdepth 3 -type l -lname '*dotfiles*' -printf '%p -> %l\n'`.
  Add the links the owner named (`~/.agents` and the work Git identity link), even if the
  search misses them.
- [ ] 1.4 Classify each link. For each one, check whether its target exists today
  (`test -e`). Dead links are either re-created by Stow (their package exists on `main`), or
  handled under D2 and D3. Save this list to the backup folder (see Backup plan).

**2. Backup (before anything changes)**

- [ ] 2.1 Make the backup folder and archive the items in the Backup plan below.
- [ ] 2.2 Verify the archive: `tar -tzf` lists the expected entries, and `sha256sum -c` passes.
- [ ] 2.3 Owner confirms the backup exists. Do not continue without this.

**3. Replace the stale clone**

- [ ] 3.1 Owner approves moving the stale clone aside. Then:
  `mv ~/workspace/dotfiles ~/workspace/dotfiles-stale-v0.0.1`. Nothing is deleted.
- [ ] 3.2 Clone fresh: `git clone git@github.com:jeremyspofford/dotfiles.git ~/workspace/dotfiles`.
- [ ] 3.3 Record `git -C ~/workspace/dotfiles rev-parse HEAD`. Check that `packages/shell`,
  `packages/git` and `packages/starship` exist, and that no `home/` directory exists.

**4. Fix dead links**

- [ ] 4.1 Owner approves the list from step 1.4, path by path.
- [ ] 4.2 Remove only the approved dead links with `rm <link>` (never `rm -r`). Do not
  hand-edit links to point somewhere new. Links that should be managed are created by Stow in
  step 6.

**5. Resolve conflicts (regular files that chezmoi wrote)**

- [ ] 5.1 Dry run, to list conflicts:
  `stow --no-folding -n -v -d ~/workspace/dotfiles/packages -t "$HOME" shell git starship`.
  Stow refuses to replace regular files it does not own. Expect those errors.
- [ ] 5.2 For each conflicting file, show the difference:
  `diff -u ~/workspace/dotfiles/packages/<pkg>/<path> "$HOME/<path>"`. Write the result to the
  migration log.
- [ ] 5.3 Owner decides per file: take the repo version, or keep machine-only content in a
  `*.local` file. Never add machine-only values to a package.
- [ ] 5.4 Move each approved regular file into the backup folder (not delete it). Repeat 5.1
  until it runs clean.
- [ ] 5.5 Do not use `stow --adopt` or `--override`. Adopt copies machine content into the repo
  working tree and overwrites repo files. Override is the same risk.

**6. Apply**

- [ ] 6.1 Apply the packages from D1:
  `stow --no-folding -v -d ~/workspace/dotfiles/packages -t "$HOME" shell git starship`.
- [ ] 6.2 Confirm `~/.gitconfig` was not touched. It belongs to the machine (`L0`
  design choice). Shared Git defaults come from `~/.config/git/config`.

**7. Retire chezmoi (per D4)**

- [ ] 7.1 Do not run `chezmoi apply` on the Dell after step 6. It would replace the symlinks
  with copies.
- [ ] 7.2 Keep the chezmoi source and binary until D4 says otherwise.

**8. Verify**

- [ ] V1. Stow dry run reports no actions:
  `stow --no-folding -n -v -d ~/workspace/dotfiles/packages -t "$HOME" shell git starship`.
- [ ] V2. No link points into the repo that is broken:
  `find "$HOME" -maxdepth 3 -xtype l -lname '*dotfiles*'` prints nothing.
- [ ] V3. Every file in each applied package exists at its target as a link, and the target
  resolves. Script the check over `find packages/<pkg> -type f`.
- [ ] V4. `git -C ~/workspace/dotfiles status --porcelain` is empty, and HEAD equals the SHA
  from step 3.3.
- [ ] V5. Interactive `zsh -i -c exit` and `bash -i -c exit` print nothing on stderr. Also
  open a new terminal.
- [ ] V6. Machine-only files are unchanged. Compare `sha256sum` of `~/.gitconfig`,
  `~/.zshrc.local` and `~/.config/dotfiles/domain` (if present) with the backup. Never print
  `~/.ssh` or `~/.secrets`.
- [ ] V7. Shell loads with no version manager on `PATH`. Confirm `mise` and `asdf` are not
  required: start a shell where `command -v mise asdf` finds nothing, and check it still loads.
- [ ] V8. Record the result in the migration log. Owner confirms.

**9. Record (separate PR, not on the Dell)**

- [ ] 9.1 Update the Dell row in `STATE.md` (`O-5`, `O-6`: "merged" and "verified live" in
  separate columns).
- [ ] 9.2 Update `docs/inventory/DELL-XPS-8950.md` and the Dell rows in `docs/inventory/GAPS.md`.

### Backup plan

- Location: `~/backups/dotfiles-migration-<YYYY-MM-DD>/`, outside both the repo and
  `~/workspace`.
- Archive, storing symlinks as links (never `--dereference`):
  1. The whole stale clone, including `.git`: `tar -C ~/workspace -czf ... dotfiles`.
  2. Every path from step 1.3 and 1.4, including the links and their `readlink` targets.
  3. Every path from `chezmoi managed`, plus `~/.local/share/chezmoi` if present.
  4. `~/.gitconfig` and `~/.config/git/` (machine-owned, so they are backed up, not changed).
  5. The inventory output from step 1 and the migration log.
- Written to the folder as well: `readlink` output, and a `sha256sum` list of every archived
  regular file.
- Excluded on purpose, because this migration does not touch them and they hold secrets:
  `~/.ssh`, `~/.secrets`, `~/.aws`, `~/.azure`, `~/.kube`, `~/.docker`, `~/.config/gh`.
- Retention: keep until 14 days after phase 1 verifies and the owner approves. Do not delete
  the backup in the same session that made it.
- There is no pre-apply backup feature in the tool. Open question Q6 is unanswered, so this
  manual backup is the only safety net.

### Rollback plan

Use the first step that fixes the problem. Check after each.

- R1. Remove only the links this migration created:
  `stow --no-folding -D -v -d ~/workspace/dotfiles/packages -t "$HOME" shell git starship`.
  `stow -D` removes only links that point into the packages tree.
- R2. Restore regular files moved aside in step 5.4. Extract the exact paths from the archive
  into `/tmp/restore-check` first, diff them, then copy into place.
- R3. Restore dead links from the step 1.4 list only if the owner asks. They were already dead,
  so restoring them changes nothing that works.
- R4. Put the stale clone back: `mv ~/workspace/dotfiles ~/workspace/dotfiles-fresh-aside`,
  then `mv ~/workspace/dotfiles-stale-v0.0.1 ~/workspace/dotfiles`. Keep the fresh clone
  aside; do not delete it.
- R5. chezmoi: run `chezmoi diff` first. Run `chezmoi apply` only if the source is intact and
  the owner approves.
- R6. After any rollback, check V5 (shell starts) and V6 (checksums match the backup).
- Last resort: the archive holds the full pre-migration state. Restore from it.

### Phase 1 is done when

- V1 to V7 pass, and the owner has confirmed the migration log.
- The `STATE.md` and inventory updates (9.1 and 9.2) are merged.
- 14 days have passed without the owner reporting a problem, and the owner has decided D4.

---

## Phase 2: Ongoing maintenance of the packages layout

Repeat these as changes land. None of them need a machine change.

- [ ] M1. Keep `packages/` manager-free. `tests/apply.sh` already fails on `.chezmoi*`,
  `*.tmpl`, `dot_*` and `.stow*` files; CI runs it. Keep that guard and do not weaken it.
- [ ] M2. Run the apply tests in CI for each supported mode (`rsync`, `stow --no-folding`,
  `chezmoi import` on POSIX; `robocopy` and `chezmoi import` on Windows). This matches
  `L0-1` and the builder choice about clean applies.
- [ ] M3. Drift check on each applied machine, after each release: `stow --no-folding -n -v`
  for the packages that machine uses. Record the result in `STATE.md` (merged and verified
  columns kept apart, `O-6`).
- [ ] M4. Update `STATE.md` at every milestone (`O-5`).
- [ ] M5. Keep public text free of personal and employer names, as the proposal requires.
  Work names, hostnames beyond those already public, and credentials stay out of tracked files.
- [ ] M6. Refresh stale docs. `docs/proposals/ai-agent-config-sync.md` still shows the old
  `packages/agents` tree. The spec says it is historical, so add a note at the top, not a
  rewrite. `README.md` names `.agents/skills/dotfiles-setup/SKILL.md`; confirm it still matches
  the apply commands.
- [ ] M7. Releases follow `R-1` to `R-3`: release-please drives them, the version cap guard
  (`scripts/check-version-cap.py`) runs in CI and on `main`, and 1.0.0 happens only when the
  owner declares it.
- [ ] M8. Each change to a package goes through one PR with CI green and a fresh-context review
  (`O-2`).

---

## Phase 3: Later, after phase 1 is verified

- [ ] L3-1. Native Windows PowerShell on the Dell: verify `packages/powershell/` and
  `manifests/winget.json` live (issue #16). Needs SSH or direct access to the Dell.
- [ ] L3-2. The other WSL instances on the Dell: bring them onto the current layout one at a
  time, using the phase 1 steps. Decide per instance what it applies.
- [ ] L3-3. Decide whether the Dell gets the opt-in packages (`nvim`, `tmux`, `herdr`, `mise`),
  per D1.
- [ ] L3-4. Retire or remove chezmoi on the Dell, per D4.

---

## Pending owner decisions (open questions, not implemented)

These come from `docs/spec/open-questions.md`. Status for each: awaiting owner ruling. Do
not implement any of them until the owner rules.

| # | Question | Options | Current practice | What this roadmap needs |
|---|---|---|---|---|
| Q1 | Secrets backend | none, age, 1Password, Bitwarden/Vaultwarden, sops | No secrets stored. `~/.secrets` is read if present and never managed | Nothing for phase 1. Any later secrets work waits for this |
| Q3 | Sync transport | GitHub, GitLab, self-hosted, plain SSH, local-only | GitHub over SSH on every machine | Nothing for phase 1 |
| Q5 | Update behaviour | manual, check-and-notify, auto-apply | Manual `git pull --ff-only` and re-apply | Phase 2 M3 assumes manual. A change here changes M3 |
| Q6 | Pre-apply backups | on, off | Off (no tool feature). Phase 1 backs up by hand | Phase 1 step 2 is a manual stand-in. If the owner rules "on", it becomes a tool feature later |

Also still open, not requested in this list, and not blocking phase 1: Q2 (system package
manager, pluggable per machine), Q7 (the TUI question, wording not recorded), and Q8 to Q20
(agent-module questions, partly settled by `L0-8`; remaining wording not recorded). Their
wording was not supplied, so it is not guessed here.

Dell decisions D1 to D4 are listed under phase 1.
