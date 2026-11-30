#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
failures=0
check() {
    local required=$1 label=$2; shift 2
    if "$@" >/dev/null 2>&1; then printf '[OK] %s\n' "$label"
    elif [ "$required" = yes ]; then printf '[FAIL] %s\n' "$label"; failures=$((failures+1))
    else printf '[WARN] %s\n' "$label"; fi
}
printf 'Development Environment Doctor\nSystem: %s %s (%s)\n' "$PLATFORM" "$(uname -m)" "$DOTFILES_PROFILE"
check yes "Package manager" command -v "$MANAGER"
while IFS=$'\t' read -r name cmd profile brew_pkg apt_pkg minimum required release; do
    [[ "$name" != \#* && -n "$name" ]] || continue
    active "$profile" || continue
    check "$required" "$name >= $minimum" check_tool "$cmd" "$minimum"
done < "$ROOT/manifests/tools.tsv"
check yes 'Chezmoi config' test -f "$CONFIG/chezmoi.toml"
check yes 'Managed configuration paths' cm managed
check yes 'Zsh syntax' zsh -n "$HOME/.zshrc"
check yes 'tmux terminfo' infocmp tmux-256color
check yes 'Plugin lockfile' python3 -m json.tool "$HOME/.config/nvim/lazy-lock.json"
while IFS=$'\t' read -r kind name url commit; do
    [[ "$kind" != \#* && -n "$kind" ]] || continue
    case "$kind" in zsh) dir="$DATA/dotfile/plugins/$name";; tmux) dir="$HOME/.config/tmux/plugins/$name";; esac
    check yes "$kind: $name" test "$(git -C "$dir" rev-parse HEAD 2>/dev/null || true)" = "$commit"
done < "$ROOT/manifests/plugins.lock"
check yes 'Neovim plugin revisions' python3 "$ROOT/scripts/check-lock.py"
if [ "$DOTFILES_PROFILE" != minimal ]; then
    check yes 'Mason versions and Treesitter parsers' python3 "$ROOT/scripts/check-languages.py"
fi
check yes 'Managed configuration matches source' bash -c 'source "$1/scripts/common.sh"; [ -z "$(cm diff)" ]' _ "$ROOT"
if [ "$PLATFORM" = macos ]; then check no 'Clipboard' command -v pbcopy
else check no 'Clipboard' command -v xclip; fi
printf 'Result: %s required failures\n' "$failures"
[ "$failures" -eq 0 ]
