# Purpose: Load interactive configuration in Bash login shells.
# Usage: Bash reads this file when a login shell starts.
if [[ -d "$HOME/.local/bin" ]]; then
	case ":$PATH:" in
	*":$HOME/.local/bin:"*) ;;
	*) export PATH="$HOME/.local/bin:$PATH" ;;
	esac
fi
# Login Bash sessions use the same managed startup as interactive non-login Bash.
if [[ -r "$HOME/.bashrc" ]]; then
	. "$HOME/.bashrc"
fi
