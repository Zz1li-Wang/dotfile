#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
export PATH="$HOME/.local/bin:$PATH"
for prefix in /opt/homebrew /usr/local; do
    [ ! -x "$prefix/bin/brew" ] || export PATH="$prefix/bin:$PATH"
done
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
DOTFILES_PROFILE="${DOTFILES_PROFILE:-$(cat "$CONFIG/profile" 2>/dev/null || printf development)}"
export DOTFILES_PROFILE
case "$DOTFILES_PROFILE" in minimal|development|desktop) ;; *) echo "Invalid profile: $DOTFILES_PROFILE" >&2; exit 2;; esac
case "$(uname -s)" in Darwin) PLATFORM=macos; MANAGER=brew;; Linux) PLATFORM=ubuntu; MANAGER=apt-get; grep -qi microsoft /proc/version && PLATFORM=wsl || :;; *) echo 'Unsupported OS' >&2; exit 2;; esac
active() {
    case "$1:$DOTFILES_PROFILE" in minimal:*|development:development|development:desktop|desktop:desktop) return 0;; *) return 1;; esac
}
version_at_least() {
    awk -v a="$1" -v b="$2" 'BEGIN {split(a,x,".");split(b,y,".");for(i=1;i<=4;i++){if(x[i]+0>y[i]+0)exit 0;if(x[i]+0<y[i]+0)exit 1}exit 0}'
}
check_tool() {
    local cmd=$1 min=$2 version
    if [ "$cmd" = font:JetBrainsMono ]; then
        find "$HOME/Library/Fonts" "$HOME/.local/share/fonts" /Library/Fonts /usr/share/fonts -iname '*JetBrainsMono*NerdFont*' 2>/dev/null | grep -q . && return 0
        return 1
    fi
    command -v "$cmd" >/dev/null || return 1
    [ "$min" = - ] && return 0
    version=$("$cmd" --version 2>&1 | head -1 | sed -E 's/^[^0-9]*([0-9]+(\.[0-9]+)+).*/\1/' || true)
    if [ "$cmd" = tmux ]; then version=$(tmux -V | awk '{print $2}'); fi
    [[ "$version" =~ ^[0-9]+\.[0-9]+ ]] && version_at_least "$version" "$min"
}
cm() { chezmoi --source "$ROOT" --destination "$HOME" --config "$CONFIG/chezmoi.toml" "$@"; }
