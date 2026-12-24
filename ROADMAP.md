# Roadmap

Written 2026-12-24 from the spec in `docs/spec/` and the proposal in `docs/proposals/`, and
revised the same day after the owner's rulings on secrets, update behaviour and pre-apply
backups, and sync transport (see "Ruled designs"). This is a plan. Nothing here has been run on
a machine yet. Rulings in the spec are settled. Sync transport (Q3) is ruled. The questions
still open are listed under "Pending owner decisions"; none of them blocks phase 1. None is
implemented.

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
at each milestone; keep "merged" and "verified live" apart). The owner's Dec 24 rulings
(secrets, update behaviour, pre-apply backups, sync transport) are designed below.

---

## Ruled designs (owner rulings, 2026-12-24)

These four were open questions (Q1, Q3, Q5, Q6) and are now ruled. The designs below are the
plan for them. Layer 0 stays manager-free: this repo holds the packages and the rules that
apply to them, and the settings and snapshot mechanics belong to the apply tool (Fleet,
Layer 1, or a hand run of Stow until Fleet does it). Nothing here is built yet.

### Secrets (ruling: combination, per secret)

Each secret the owner uses gets one of two homes, chosen per secret:

- **1Password reference.** The shell or a tool asks `op` for the value when the vault is
  unlocked. The value stays in 1Password.
- **`~/.secrets` file.** Mode `0600`, owned by the user, sourced by the shell (today
  `packages/shell/.commonrc` already does this when the file exists), never committed.

Rules that follow:

- The repo holds no secret values, and no `~/.secrets` file. Tracked files are checked for
  secret-shaped text (task M9).
- A locked 1Password vault must not break shell start. A reference that does not resolve
  leaves that one variable unset. V5 covers this.
- Whether `op://` reference lines are committed is not part of the ruling. Default: keep
  them in the machine-only `~/.secrets` file, not in the repo.
- Checks never print a secret. Use `stat -c %a ~/.secrets` (expect `600`) and existence
  checks only, never `cat`.

### Update behaviour (ruling: user setting, auto or manual, from v1)

- Each machine, or each profile, has an update mode: `auto` (a change on `main` is pulled
  and applied) or `manual` (the change is pulled and reported, and the owner runs the apply).
  Jeremy's machines lean `auto`.
- The setting lives in Fleet's profile (`~/.fleet/profile.toml`, changed with `dotfleet`),
  not in `packages/`. Proposed, not ruled: a per-machine value overrides the profile value.
- `auto` always takes a pre-apply snapshot first (see the next section). A failed snapshot
  stops the apply.
- Phase 1 of this plan stays hand-run and `manual`, because its steps need owner approval.
  `auto` is for after phase 1 verifies (task M10).

### Pre-apply backups (ruling: on, standing rule)

- Standing rule: no apply runs without a snapshot taken first. This holds for hand runs of
  Stow, for `auto` mode, and for `manual` mode alike.
- Snapshot: an archive of the paths the apply will touch, with symlinks stored as links
  (never dereferenced), a `sha256sum` list, and the `readlink` output. It is written outside
  the repo, under `~/backups/`. It excludes the secret and credential paths listed in the
  Backup plan.
- Rollback: every snapshot must have a rollback path that has been run once. The steps in
  the Rollback plan (R1 to R6) are the phase 1 instance of this.
- Phase 1's tarball, in the Backup plan below, is the first snapshot under this rule. It is
  made by hand because the apply tool does not take snapshots yet.
- Retention is not ruled. Default: keep every snapshot until the owner says otherwise.

### Sync transport (ruling: any git remote, GitHub the default example)

- Sync transport is ruled for the Fleet/dotfiles system. Transport is any git remote.
- GitHub is the default example in the docs and the default remote in this plan.
- Self-hosted git and plain SSH remotes are equally supported.
- The system stays provider-agnostic. It never depends on GitHub specifically.
- Current practice (not a ruling): GitHub over SSH on every machine. That is one valid
  remote, not the required one.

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
- [ ] 3.2 Clone fresh from the default remote:
  `git clone git@github.com:jeremyspofford/dotfiles.git ~/workspace/dotfiles`.
  Any git remote works (see "Ruled designs"); this is the default example.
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
- This archive is the pre-apply snapshot required by the standing rule in "Ruled designs"
  (pre-apply backups). It is manual only because the tool does not take snapshots yet. Until
  it does, every hand apply on any machine needs the same snapshot first.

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
- [ ] M3. Drift check on each applied machine, after each release and after each apply: `stow
  --no-folding -n -v` for the packages that machine uses. On an `auto` machine the check runs
  after the automatic apply, not only after a manual one. Record the result in `STATE.md`
  (merged and verified columns kept apart, `O-6`).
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
- [ ] M9. Secrets guard. Add a check to `tests/` that fails when a tracked file holds
  secret-shaped text (token prefixes, private key headers, `op://` lines, `KEY=value`
  pairs for known key names). Keep the check on values, never print a match in full. Owner
  to confirm the pattern list before it is added.
- [ ] M10. Update modes. Confirm the packages apply cleanly under both `auto` and `manual`
  (the CI apply tests in M2 cover the apply itself). `auto` is turned on per machine only
  after phase 1 verifies, and only after the pre-apply snapshot works on that machine.
- [ ] M11. Pre-apply snapshot. Every apply path (hand Stow, Fleet `manual`, Fleet `auto`)
  takes the snapshot from "Ruled designs" first. Test the rollback once per apply path, and
  record it in `STATE.md` as a milestone, the same way as a release.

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

Ruled on 2026-12-24 and moved into "Ruled designs": Q1 (secrets backend, combination),
Q3 (sync transport, any git remote with GitHub as the default example), Q5 (update
behaviour, user setting with auto or manual, from v1) and Q6 (pre-apply backups, on).
`docs/spec/open-questions.md` still lists them as open and has not been updated yet.

Also still open, not requested in this list, and not blocking phase 1: Q2 (system package
manager, pluggable per machine), Q7 (the TUI question, wording not recorded), and Q8 to Q20
(agent-module questions, partly settled by `L0-8`; remaining wording not recorded). Their
wording was not supplied, so it is not guessed here.

Dell decisions D1 to D4 are listed under phase 1.
