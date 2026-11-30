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
# A Git-backed legacy Neovim directory must not retain obsolete tracked
# plugin specs, but unmanaged local configuration must survive.
mkdir -p "$host/legacy/lua/plugins"
printf 'old spec\n' > "$host/legacy/lua/plugins/obsolete.lua"
printf 'local override\n' > "$host/legacy/local.lua"
printf '[user]\n name = Local Test\n' > "$host/home/.gitconfig"
git init -q "$host/legacy"
git -C "$host/legacy" add init.lua lua/plugins/obsolete.lua
backup=$(HOME="$host/home" XDG_STATE_HOME="$host/state" DOTFILES_PROFILE=development python3 "$root/scripts/backup.py" --detach-symlinks)
test ! -e "$host/home/.config/nvim/lua/plugins/obsolete.lua"
test "$(cat "$host/home/.config/nvim/local.lua")" = "local override"
test -f "$backup/resolved/.config/nvim/lua/plugins/obsolete.lua"
test -f "$host/legacy/lua/plugins/obsolete.lua"
printf 'Backup and legacy symlink migration passed\n'
