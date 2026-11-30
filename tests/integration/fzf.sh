#!/usr/bin/env bash
set -euo pipefail
fixture=$(mktemp -d)
socket=dotfiles-fzf-$$
cleanup() {
    tmux -L "$socket" kill-server 2>/dev/null || true
    rm -rf "$fixture"
}
trap cleanup EXIT
printf 'fixture\n' > "$fixture/needle.txt"
printf 'other\n' > "$fixture/other.txt"
tmux -L "$socket" -f /dev/null new-session -d -x 120 -y 30 -c "$fixture" "nvim -i NONE"
sleep 1
tmux -L "$socket" send-keys ':FzfLua files' Enter
for attempt in $(seq 1 30); do
    if tmux -L "$socket" capture-pane -p | grep -q 'needle.txt'; then break; fi
    sleep 0.5
done
tmux -L "$socket" send-keys 'needle.txt'
sleep 1
tmux -L "$socket" send-keys Enter
sleep 1
tmux -L "$socket" send-keys Escape ":lua vim.fn.writefile({vim.fn.expand(\"%:t\")}, \"$fixture/result\")" Enter
for attempt in $(seq 1 20); do [ -f "$fixture/result" ] && break; sleep 0.5; done
test "$(cat "$fixture/result")" = needle.txt
printf '[OK] Interactive fzf-lua file selection in independent tmux server\n'
