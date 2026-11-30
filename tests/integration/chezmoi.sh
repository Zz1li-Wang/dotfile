#!/usr/bin/env bash
set -euo pipefail
root=$1
host=$(mktemp -d)
trap 'rm -rf "$host"' EXIT
export HOME="$host/home"
export XDG_CONFIG_HOME="$HOME/.config" XDG_STATE_HOME="$HOME/.local/state" XDG_DATA_HOME="$HOME/.local/share" XDG_CACHE_HOME="$HOME/.cache"
mkdir -p "$HOME/.config"
printf '[user]\n name = Local Test\n email = local@example.invalid\n' > "$HOME/.gitconfig"
printf 'export LOCAL_TEST=1\n' > "$HOME/.zshrc.local"
export DOTFILES_PROFILE=minimal
bash "$root/scripts/apply.sh" > "$host/apply.log"
test -f "$HOME/.config/nvim/init.lua"
test -f "$HOME/.config/nvim/lua/overseer/template/user/run_file.lua"
test ! -e "$HOME/.config/nvim/lua/overseer/template/user/literal_run_file.lua"
test ! -e "$HOME/.wezterm.lua"
test ! -e "$HOME/.config/yazi"
test "$(git config --global user.name)" = 'Local Test'
test -f "$HOME/.zshrc.local"
test -x "$HOME/.local/bin/tmux-sessionizer"
test -x "$HOME/.config/tmux/scripts/tmux-path-abbrev.sh"
bash "$root/scripts/apply.sh" >> "$host/apply.log"
test -z "$(bash -c 'source "$1/scripts/common.sh"; cm diff' _ "$root")"
export DOTFILES_PROFILE=development
bash "$root/scripts/apply.sh" >> "$host/apply.log"
test -f "$HOME/.config/yazi/yazi.toml"
test ! -e "$HOME/.wezterm.lua"
export DOTFILES_PROFILE=desktop DOTFILES_WSL_DISTRO=TestUbuntu
bash "$root/scripts/apply.sh" >> "$host/apply.log"
test -f "$HOME/.wezterm.lua"
grep -q 'TestUbuntu' "$HOME/.wezterm.lua"
test -f "$HOME/.config/yazi/yazi.toml"
printf 'Chezmoi profiles, identity preservation and idempotence passed\n'
