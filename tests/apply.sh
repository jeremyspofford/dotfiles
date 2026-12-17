#!/usr/bin/env bash
# Apply the POSIX dotfiles packages to throwaway homes using rsync, GNU Stow,
# and chezmoi import. Never touches the real home: every command runs under
# `env -i`, because inherited XDG_* variables would otherwise point tools at
# the real configuration.
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/bin"

path=$work/bin:/usr/bin:/bin:/usr/sbin:/sbin

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
ok() { printf 'ok: %s\n' "$*"; }

# Guard against manager lock-in creeping back into packages/.
bad_files=$(find "$repo/packages" \( -name '.chezmoi*' -o -name '*.tmpl' -o -name 'dot_*' -o -name '.stow*' \) -print)
[[ -z $bad_files ]] || fail "manager-specific files found in packages/: $bad_files"
ok "no manager-specific files in packages/"

# Copy only the requested optional tool binaries (not full Homebrew/user bins)
# into $work/bin so no version manager (mise/asdf) is on PATH.
copy_tool() {
	local tool=$1
	local bin_path
	if bin_path=$(command -v "$tool" 2>/dev/null); then
		ln -s "$bin_path" "$work/bin/$tool"
		return 0
	fi
	return 1
}

has_stow=0
if copy_tool stow; then
	has_stow=1
elif [[ ${REQUIRE_STOW:-0} == 1 ]]; then
	fail "stow is required (REQUIRE_STOW=1) but not installed"
fi

has_chezmoi=0
if copy_tool chezmoi; then
	has_chezmoi=1
elif [[ ${REQUIRE_CHEZMOI:-0} == 1 ]]; then
	fail "chezmoi is required (REQUIRE_CHEZMOI=1) but not installed"
fi

clean() {
	local h=$1
	shift
	env -i HOME="$h" USERPROFILE="$h" PATH="$path" TERM=dumb LANG="${LANG:-C.UTF-8}" "$@"
}

for manager in mise asdf; do
	clean "$work" sh -c "command -v $manager" >/dev/null 2>&1 &&
		fail "$manager is on PATH; the test proves nothing"
done
ok "no version manager on PATH"

pkgs=(shell git starship nvim tmux herdr mise)

seed_existing() {
	local h=$1
	mkdir -p "$h/.ssh" "$h/.config/herdr" "$h/.config/nvim" "$h/.config/mise"
	printf '[user]\n\tname = Keep Me\n' >"$h/.gitconfig"
	printf 'Host keep\n' >"$h/.ssh/config"
	printf 'keep-unmanaged\n' >"$h/.config/unmanaged.txt"
	printf '{"local":true}\n' >"$h/.config/herdr/session.json"
	printf 'keep-nvim-local\n' >"$h/.config/nvim/local-note.txt"
	printf 'keep-mise-local\n' >"$h/.config/mise/local-note.txt"
}

verify_home() {
	local h=$1
	local label=$2

	[[ $(cd "$h" && clean "$h" git config pull.ff) == only ]] ||
		fail "$label: shared Git defaults are not in effect"
	[[ $(cd "$h" && clean "$h" git config --global user.name) == "Keep Me" ]] ||
		fail "$label: existing .gitconfig was overwritten"
	[[ $(cat "$h/.ssh/config") == "Host keep" ]] ||
		fail "$label: existing .ssh/config was changed"
	[[ $(cat "$h/.config/unmanaged.txt") == "keep-unmanaged" ]] ||
		fail "$label: unmanaged file in ~/.config was lost"
	[[ -f $h/.config/nvim/init.lua ]] ||
		fail "$label: missing ~/.config/nvim/init.lua"
	[[ -f $h/.tmux.conf ]] ||
		fail "$label: missing ~/.tmux.conf"
	[[ -f $h/.config/herdr/config.toml ]] ||
		fail "$label: missing ~/.config/herdr/config.toml"
	[[ -f $h/.config/mise/config.toml ]] ||
		fail "$label: missing ~/.config/mise/config.toml"
	[[ $(cat "$h/.config/herdr/session.json") == '{"local":true}' ]] ||
		fail "$label: unmanaged ~/.config/herdr/session.json was changed"
	[[ $(cat "$h/.config/nvim/local-note.txt") == "keep-nvim-local" ]] ||
		fail "$label: unmanaged ~/.config/nvim/local-note.txt was changed"
	[[ $(cat "$h/.config/mise/local-note.txt") == "keep-mise-local" ]] ||
		fail "$label: unmanaged ~/.config/mise/local-note.txt was changed"
	[[ ! -e $h/Documents/PowerShell/Microsoft.PowerShell_profile.ps1 ]] ||
		fail "$label: Windows PowerShell profile applied to POSIX home"

	for shell in bash zsh; do
		clean "$h" sh -c "command -v $shell" >/dev/null || fail "$shell is not installed"
		local output
		output=$(cd "$h" && clean "$h" "$shell" -ic 'alias gs >/dev/null && echo READY' 2>&1 </dev/null |
			grep -vE 'cannot set terminal process group|no job control|Inappropriate ioctl' || true)
		[[ $output == READY ]] || fail "$label: $shell startup printed: $output"
	done
	ok "$label: git defaults, preserved local files, and bash/zsh startup"
}

# --- Mode 1: Plain copy (rsync) ---
home_rsync=$work/home-rsync
seed_existing "$home_rsync"
for pkg in "${pkgs[@]}"; do
	clean "$home_rsync" rsync -aO "$repo/packages/$pkg/" "$home_rsync/"
done
second_rsync=""
for pkg in "${pkgs[@]}"; do
	out=$(clean "$home_rsync" rsync -aiO "$repo/packages/$pkg/" "$home_rsync/")
	second_rsync+=$out
done
[[ -z $second_rsync ]] || fail "rsync: second apply changed: $second_rsync"
ok "rsync: applies cleanly and is idempotent"
verify_home "$home_rsync" "rsync"

# --- Mode 2: GNU Stow (--no-folding) ---
if [[ $has_stow == 1 ]]; then
	home_stow=$work/home-stow
	seed_existing "$home_stow"
	clean "$home_stow" stow --no-folding -d "$repo/packages" -t "$home_stow" "${pkgs[@]}"
	[[ -L $home_stow/.zshrc ]] || fail "stow: ~/.zshrc is not a symlink"
	[[ -L $home_stow/.config/git/config ]] || fail "stow: ~/.config/git/config is not a symlink"
	[[ -L $home_stow/.config/nvim/init.lua ]] || fail "stow: ~/.config/nvim/init.lua is not a symlink"
	[[ -L $home_stow/.tmux.conf ]] || fail "stow: ~/.tmux.conf is not a symlink"
	[[ -L $home_stow/.config/herdr/config.toml ]] || fail "stow: ~/.config/herdr/config.toml is not a symlink"
	[[ -L $home_stow/.config/mise/config.toml ]] || fail "stow: ~/.config/mise/config.toml is not a symlink"
	[[ ! -L $home_stow/.config ]] || fail "stow: ~/.config was folded into a symlink"
	[[ ! -L $home_stow/.config/git ]] || fail "stow: ~/.config/git was folded into a symlink"
	[[ ! -L $home_stow/.config/nvim ]] || fail "stow: ~/.config/nvim was folded into a symlink"
	[[ ! -L $home_stow/.config/herdr ]] || fail "stow: ~/.config/herdr was folded into a symlink"
	[[ ! -L $home_stow/.config/mise ]] || fail "stow: ~/.config/mise was folded into a symlink"
	clean "$home_stow" stow --no-folding --restow -d "$repo/packages" -t "$home_stow" "${pkgs[@]}"
	ok "stow: applies with --no-folding and restows cleanly"
	verify_home "$home_stow" "stow"
	clean "$home_stow" stow -D -d "$repo/packages" -t "$home_stow" starship herdr mise
	[[ ! -e $home_stow/.config/starship.toml ]] || fail "stow -D: starship.toml was not removed"
	[[ ! -e $home_stow/.config/herdr/config.toml ]] || fail "stow -D: herdr config.toml was not removed"
	[[ ! -e $home_stow/.config/mise/config.toml ]] || fail "stow -D: mise config.toml was not removed"
	[[ -L $home_stow/.zshrc && -L $home_stow/.config/git/config ]] ||
		fail "stow -D: sibling packages were affected"
	[[ $(cat "$home_stow/.config/unmanaged.txt") == "keep-unmanaged" ]] ||
		fail "stow -D: unmanaged file in ~/.config was affected"
	[[ $(cat "$home_stow/.config/herdr/session.json") == '{"local":true}' ]] ||
		fail "stow -D: unmanaged ~/.config/herdr/session.json was affected"
	[[ $(cat "$home_stow/.config/mise/local-note.txt") == "keep-mise-local" ]] ||
		fail "stow -D: unmanaged ~/.config/mise/local-note.txt was affected"
	ok "stow: uninstalls packages cleanly without affecting siblings or runtime files"
else
	ok "stow: skipped (not installed; set REQUIRE_STOW=1 to enforce)"
fi

# --- Mode 3: chezmoi import ---
if [[ $has_chezmoi == 1 ]]; then
	home_chezmoi=$work/home-chezmoi
	seed_existing "$home_chezmoi"
	clean "$home_chezmoi" chezmoi init </dev/null
	for pkg in "${pkgs[@]}"; do
		archive=$work/$pkg.tar
		COPYFILE_DISABLE=1 tar -C "$repo/packages/$pkg" -cf "$archive" .
		clean "$home_chezmoi" chezmoi import --destination "$home_chezmoi" "$archive"
	done
	clean "$home_chezmoi" chezmoi apply --force </dev/null
	clean "$home_chezmoi" chezmoi verify || fail "chezmoi: verify found differences"
	changes=$(clean "$home_chezmoi" chezmoi apply --verbose </dev/null)
	[[ -z $changes ]] || fail "chezmoi: second apply changed: $changes"
	appledouble=$(find "$home_chezmoi" -name '._*' -print)
	[[ -z $appledouble ]] || fail "chezmoi: AppleDouble files leaked: $appledouble"
	ok "chezmoi: import, apply, verify, and second apply clean"
	verify_home "$home_chezmoi" "chezmoi"
else
	ok "chezmoi: skipped (not installed; set REQUIRE_CHEZMOI=1 to enforce)"
fi

# With a version manager present, it is activated but nothing is installed.
# Place the fake mise in $HOME/.local/bin so it precedes Homebrew on dev Macs.
mkdir -p "$home_rsync/.local/bin"
# shellcheck disable=SC2016 # expands inside the child login shell
[[ $(clean "$home_rsync" bash -lc 'printf %s "$PATH"') == *"$home_rsync/.local/bin"* ]] ||
	fail "non-interactive bash login shell missing ~/.local/bin on PATH"
ok "non-interactive bash login shell includes ~/.local/bin"

# shellcheck disable=SC2016 # expands inside the fake mise
printf '#!/bin/sh\n[ "$1" = activate ] && echo "export FAKE_MISE=$2" || echo "called: $*" >>"$HOME/mise-misuse"\n' >"$home_rsync/.local/bin/mise"
chmod +x "$home_rsync/.local/bin/mise"
# shellcheck disable=SC2016 # expands inside the child shell
[[ $(cd "$home_rsync" && clean "$home_rsync" bash -ic 'echo "$FAKE_MISE"' 2>/dev/null </dev/null) == bash ]] ||
	fail "installed mise was not activated in bash"
# shellcheck disable=SC2016 # expands inside the child shell
[[ $(cd "$home_rsync" && clean "$home_rsync" zsh -ic 'echo "$FAKE_MISE"' 2>/dev/null </dev/null) == zsh ]] ||
	fail "installed mise was not activated in zsh"
[[ ! -e $home_rsync/mise-misuse ]] || fail "mise was used beyond activation"
ok "an installed mise is only activated in bash and zsh"

if nvim_bin=$(command -v nvim 2>/dev/null); then
	nvim_out=$(clean "$home_rsync" "$nvim_bin" --headless -u "$home_rsync/.config/nvim/init.lua" '+echo "NVIM_OK"' +qa 2>&1)
	[[ $nvim_out == *NVIM_OK* ]] || fail "nvim headless startup failed: $nvim_out"
	ok "nvim headless baseline loads cleanly"
fi
