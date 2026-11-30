#!/usr/bin/env bash
set -euo pipefail
root=$1
host=$(mktemp -d)
trap 'rm -rf "$host"' EXIT
printf '[user]\n name = Local Test\n email = local@example.invalid\n[core]\n editor = vim\n' > "$host/original"
"$root/home/modify_dot_gitconfig" < "$host/original" > "$host/first"
"$root/home/modify_dot_gitconfig" < "$host/first" > "$host/second"
cmp "$host/first" "$host/second"
test "$(git config --file "$host/second" user.name)" = 'Local Test'
test "$(git config --file "$host/second" core.editor)" = vim
printf '[OK] Git identity/include modification is idempotent\n'
