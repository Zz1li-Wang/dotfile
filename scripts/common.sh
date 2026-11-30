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
detect_platform() {
    case "$1" in
        Darwin) printf macos;;
        Linux) if [[ "${2:-}" =~ [Mm][Ii][Cc][Rr][Oo][Ss][Oo][Ff][Tt] ]] || [ -n "${3:-}" ]; then printf wsl; else printf ubuntu; fi;;
        *) return 2;;
    esac
}
PLATFORM=$(detect_platform "$(uname -s)" "$(uname -r)" "${WSL_DISTRO_NAME:-}") || { echo 'Unsupported OS' >&2; exit 2; }
case "$PLATFORM" in macos) MANAGER=brew;; *) MANAGER=apt-get;; esac
active() {
    case "$1:$DOTFILES_PROFILE" in minimal:*|development:development|development:desktop|desktop:desktop) return 0;; *) return 1;; esac
}
version_at_least() {
    awk -v a="$1" -v b="$2" 'BEGIN {split(a,x,".");split(b,y,".");for(i=1;i<=4;i++){if(x[i]+0>y[i]+0)exit 0;if(x[i]+0<y[i]+0)exit 1}exit 0}'
}
check_tool() {
    local cmd=$1 min=$2 version
    if [ "$cmd" = python3:venv ]; then
        python3 -c "import venv, ensurepip" >/dev/null 2>&1
        return $?
    fi
    if [ "$cmd" = font:JetBrainsMono ]; then
        for directory in "$HOME/Library/Fonts" "$HOME/.local/share/fonts" /Library/Fonts /usr/share/fonts; do
            [ -d "$directory" ] || continue
            [ -z "$(find "$directory" -iname '*JetBrainsMono*NerdFont*' -print -quit 2>/dev/null)" ] || return 0
        done
        return 1
    fi
    command -v "$cmd" >/dev/null || return 1
    [ "$min" = - ] && return 0
    if [ "$cmd" = tmux ]; then
        version=$(tmux -V | awk '{print $2}')
    else
        version=$("$cmd" --version 2>&1 | head -1 | sed -E 's/^[^0-9]*([0-9]+(\.[0-9]+)+).*/\1/' || true)
    fi
    [[ "$version" =~ ^[0-9]+\.[0-9]+ ]] && version_at_least "$version" "$min" || return 1
    if [ "$cmd" = cargo ]; then
        command -v rustc >/dev/null || return 1
        version=$(rustc --version | awk '{print $2}')
        version_at_least "$version" "$min" || return 1
    fi
    return 0
}
cm() { chezmoi --source "$ROOT" --destination "$HOME" --config "$CONFIG/chezmoi.toml" "$@"; }
write_cm_config() {
    python3 - "$1" "$CONFIG/chezmoi.toml" "$ROOT" <<'PYCONFIG'
import json, os, pathlib, re, sys
target, previous, source = map(pathlib.Path, sys.argv[1:])
distro = os.environ.get("DOTFILES_WSL_DISTRO")
if distro is None and previous.exists():
    match = re.search(r'^wsl_distro\s*=\s*(.+)$', previous.read_text(), re.M)
    if match:
        distro = json.loads(match.group(1))
target.write_text('sourceDir = '+json.dumps(str(source))+'\n[data]\nprofile = '+json.dumps(os.environ['DOTFILES_PROFILE'])+'\nwsl_distro = '+json.dumps(distro or 'Ubuntu')+'\n')
PYCONFIG
}
# Atomically clone into a sibling directory; failed/interrupted clones never
# replace an existing plugin checkout.
restore_git() (
    local dir=$1 url=$2 commit=$3 staging attempt
    if [ ! -d "$dir/.git" ] && [ ! -f "$dir/.git" ]; then
        if [ -d "$dir" ]; then rmdir "$dir" 2>/dev/null || { echo "Not a Git checkout: $dir" >&2; return 1; }; fi
        [ ! -e "$dir" ] || { echo "Not a Git checkout: $dir" >&2; return 1; }
        mkdir -p "$(dirname "$dir")"
        staging=$(mktemp -d "$(dirname "$dir")/.plugin-clone.XXXXXX")
        trap 'rm -rf "$staging"' EXIT
        for attempt in 1 2 3; do
            if git clone "$url" "$staging"; then break; fi
            [ "$attempt" -lt 3 ] || return 1
            rm -rf "$staging"
            mkdir -p "$staging"
            sleep "$attempt"
        done
        mv "$staging" "$dir" || return 1
    fi
    [ -z "$(git -C "$dir" status --porcelain)" ] || { echo "Local changes: $dir" >&2; return 1; }
    [ "$(git -C "$dir" rev-parse HEAD)" != "$commit" ] || return 0
    git -C "$dir" cat-file -e "$commit^{commit}" 2>/dev/null || git -C "$dir" fetch origin "$commit"
    git -C "$dir" checkout --detach "$commit"
)
