#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
# Explicitly update active package-manager packages only.
while IFS=$'\t' read -r name cmd profile brew_pkg apt_pkg minimum required release; do
    [[ "$name" != \#* && -n "$name" ]] || continue
    active "$profile" || continue
    if [ "$MANAGER" = brew ] && [ "$brew_pkg" != '-' ]; then
        if [[ "$brew_pkg" == --cask:* ]]; then brew upgrade --cask "${brew_pkg#--cask:}" || [ "$required" = no ]; else brew upgrade "$brew_pkg" || [ "$required" = no ]; fi
    elif [ "$MANAGER" = apt-get ] && [ "$apt_pkg" != '-' ]; then
        if dpkg-query -W -f '${Status}' "$apt_pkg" 2>/dev/null | grep -q 'install ok installed'; then
            sudo apt-get install --only-upgrade -y "$apt_pkg" || [ "$required" = no ]
        fi
    fi
done < "$ROOT/manifests/tools.tsv"
# Lock Zsh and tmux plugins to the new explicitly selected HEAD revisions.
new_lock=$(mktemp)
trap 'rm -f "$new_lock"' EXIT
printf '# kind\tname\trepository\tcommit\n' > "$new_lock"
while IFS=$'\t' read -r kind name url commit; do
    [[ "$kind" != \#* && -n "$kind" ]] || continue
    case "$kind" in zsh) dir="$DATA/dotfile/plugins/$name";; tmux) dir="$HOME/.config/tmux/plugins/$name";; esac
    [ -z "$(git -C "$dir" status --porcelain)" ] || { echo "Local changes: $dir" >&2; exit 1; }
    git -C "$dir" fetch origin
    git -C "$dir" remote set-head origin --auto
    git -C "$dir" checkout --detach origin/HEAD
    printf '%s\t%s\t%s\t%s\n' "$kind" "$name" "$url" "$(git -C "$dir" rev-parse HEAD)" >> "$new_lock"
done < "$ROOT/manifests/plugins.lock"
# Deliberate lazy.nvim update; lockfile changes copied back for review.
DOTFILES_SYNC=1 nvim --headless '+Lazy! update' +qa
cp "$HOME/.config/nvim/lazy-lock.json" "$ROOT/home/dot_config/nvim/lazy-lock.json"
cp "$new_lock" "$ROOT/manifests/plugins.lock"
printf 'Review new plugin revisions with git diff before committing.\n'
