#!/usr/bin/env bash
set -euo pipefail
root=$1
source "$root/scripts/common.sh"
host=$(mktemp -d)
trap 'rm -rf "$host"' EXIT
git init -q "$host/upstream"
printf 'old\n' > "$host/upstream/plugin"
git -C "$host/upstream" add plugin
git -C "$host/upstream" -c user.name=Test -c user.email=test@example.invalid commit -qm old
old=$(git -C "$host/upstream" rev-parse HEAD)
printf 'new\n' > "$host/upstream/plugin"
git -C "$host/upstream" -c user.name=Test -c user.email=test@example.invalid commit -qam new
new=$(git -C "$host/upstream" rev-parse HEAD)
# Simulate an interrupted initial clone's empty target; restore is repeatable.
mkdir "$host/checkout"
restore_git "$host/checkout" "$host/upstream" "$old"
test "$(cat "$host/checkout/plugin")" = old
restore_git "$host/checkout" "$host/upstream" "$new"
test "$(cat "$host/checkout/plugin")" = new
restore_git "$host/checkout" "$host/upstream" "$old"
restore_git "$host/checkout" "$host/upstream" "$old"
test "$(git -C "$host/checkout" rev-parse HEAD)" = "$old"
printf 'local work\n' >> "$host/checkout/plugin"
if restore_git "$host/checkout" "$host/upstream" "$new"; then
    echo 'Unexpected overwrite of local plugin changes' >&2
    exit 1
fi
grep -q 'local work' "$host/checkout/plugin"
printf '[OK] Locked plugin restore, rollback, retry, and local change protection\n'
