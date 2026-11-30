#!/usr/bin/env bash
set -euo pipefail
root=$1
host=$(mktemp -d)
trap 'rm -rf "$host"' EXIT
mkdir -p "$host/home/.config" "$host/legacy"
printf '%s\n' 'original' > "$host/legacy/init.lua"
ln -s "$host/legacy" "$host/home/.config/nvim"
printf '%s\n' 'local identity' > "$host/home/.gitconfig"
backup=$(HOME="$host/home" XDG_STATE_HOME="$host/state" DOTFILES_PROFILE=development python3 "$root/scripts/backup.py" --detach-symlinks)
test -L "$backup/original/.config/nvim"
test "$(cat "$backup/resolved/.config/nvim/init.lua")" = original
test ! -L "$host/home/.config/nvim"
test "$(cat "$host/home/.config/nvim/init.lua")" = original
test "$(cat "$host/legacy/init.lua")" = original
test "$(cat "$backup/original/.gitconfig")" = "local identity"
rm -rf "$host/home/.config/nvim"
cp -P "$backup/original/.config/nvim" "$host/home/.config/nvim"
test -L "$host/home/.config/nvim"
test "$(cat "$host/home/.config/nvim/init.lua")" = original
printf 'Backup and legacy symlink migration passed\n'
