#!/usr/bin/env bash
# Apply the dotfiles to a throwaway home and check the result. Never touches the
# real home: every command runs under `env -i`, because inherited XDG_* variables
# would otherwise point chezmoi at the real configuration.
set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
chezmoi=$(command -v chezmoi)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
home=$work/home
mkdir -p "$home" "$work/bin"
# Only chezmoi and the system directories are on PATH, so no version manager is.
cp "$chezmoi" "$work/bin/"
path=$work/bin:/usr/bin:/bin:/usr/sbin:/sbin
case $(uname -s) in
MINGW* | MSYS* | CYGWIN*) path=$path:$(dirname "$(command -v git)") ;;
esac

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
ok() { printf 'ok: %s\n' "$*"; }
clean() {
	local h=$1
	shift
	env -i HOME="$h" USERPROFILE="$h" PATH="$path" TERM=dumb LANG="${LANG:-C.UTF-8}" \
		${SYSTEMROOT:+SYSTEMROOT="$SYSTEMROOT"} "$@"
}

for manager in mise asdf; do
	clean "$home" sh -c "command -v $manager" && fail "$manager is on PATH; the test proves nothing"
done
ok "no version manager on PATH"

clean "$home" chezmoi init --source "$repo" --apply </dev/null
clean "$home" test -f "$home/.config/chezmoi/chezmoi.toml" || fail "config escaped the test home"
ok "applies non-interactively"
! grep -q "git\(Name\|Email\)" "$home/.config/chezmoi/chezmoi.toml" || fail "blank answers were saved"
clean "$home" chezmoi --source "$repo" verify || fail "verify found differences"
changes=$(clean "$home" chezmoi --source "$repo" apply --verbose </dev/null)
[[ -z $changes ]] || fail "second apply changed: $changes"
ok "second apply changes nothing"

[[ $(cd "$work" && clean "$home" git config pull.ff) == only ]] ||
	fail "shared Git defaults are not in effect"
ok "shared Git defaults in effect"

# A machine-owned ~/.gitconfig and ~/.ssh survive.
existing=$work/existing
mkdir -p "$existing/.ssh"
printf '[user]\n\tname = Keep Me\n' >"$existing/.gitconfig"
printf 'Host keep\n' >"$existing/.ssh/config"
clean "$existing" chezmoi init --source "$repo" --apply </dev/null
[[ $(clean "$existing" git config --global user.name) == "Keep Me" ]] || fail "the existing .gitconfig was overwritten"
[[ $(cat "$existing/.ssh/config") == "Host keep" ]] || fail "the existing .ssh/config was changed"
ok "existing ~/.gitconfig and ~/.ssh/config are kept"

case $(uname -s) in
MINGW* | MSYS* | CYGWIN*)
	[[ ! -e $home/.zshrc && ! -e $home/.bashrc ]] || fail "POSIX shell files applied on Windows"
	ok "no POSIX shell files on Windows"
	exit 0
	;;
esac

for shell in bash zsh; do
	clean "$home" sh -c "command -v $shell" >/dev/null || fail "$shell is not installed"
	output=$(clean "$home" "$shell" -ic 'alias gs >/dev/null && echo READY' 2>&1 </dev/null |
		grep -vE 'cannot set terminal process group|no job control|Inappropriate ioctl' || true)
	[[ $output == READY ]] || fail "$shell startup printed: $output"
	ok "$shell starts cleanly"
done

# With a version manager present, it is activated but nothing is installed.
# shellcheck disable=SC2016 # expands inside the fake mise
printf '#!/bin/sh\n[ "$1" = activate ] && echo "export FAKE_MISE=$2" || echo "called: $*" >>"$HOME/mise-misuse"\n' >"$work/bin/mise"
chmod +x "$work/bin/mise"
# shellcheck disable=SC2016 # expands inside the child shell
[[ $(clean "$home" bash -ic 'echo "$FAKE_MISE"' 2>/dev/null </dev/null) == bash ]] || fail "installed mise was not activated"
[[ ! -e $home/mise-misuse ]] || fail "mise was used beyond activation"
ok "an installed mise is only activated"
