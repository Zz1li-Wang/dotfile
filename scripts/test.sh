#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
strict="${DOTFILES_TEST_STRICT:-0}"
skip() { printf '[SKIP] %s\n' "$*"; [ "$strict" -eq 0 ]; }
for f in "$ROOT/bootstrap" "$ROOT"/scripts/*.sh "$ROOT"/tests/integration/*.sh; do bash -n "$f"; done
zsh -n "$ROOT/home/dot_zshrc"
while IFS= read -r f; do zsh -n "$f"; done < <(find "$ROOT/home/dot_config/zsh" -type f -name '*.zsh')
python3 "$ROOT/tests/shell/manifests.py"
bash "$ROOT/tests/integration/backup.sh" "$ROOT"
# Syntax-check without loading plugins or using the user's XDG data.
nvim --headless -u NONE "+lua local ok,err=pcall(function() for _,p in ipairs(vim.fn.glob('$ROOT/home/dot_config/nvim/**/*.lua',false,true)) do assert(loadfile(p),p) end end); if not ok then print(err); vim.cmd.cquit() end" +qa
if command -v chezmoi >/dev/null; then bash "$ROOT/tests/integration/chezmoi.sh" "$ROOT"; else skip 'Chezmoi not installed; rendering/idempotence not verified'; fi
testdir=$(mktemp -d)
trap 'rm -rf "$testdir"' EXIT
if [ -d "$DATA/nvim/lazy/lazy.nvim" ]; then
    mkdir -p "$testdir/config/dotfiles" "$testdir/data"
    cp -R "$ROOT/home/dot_config/nvim" "$testdir/config/nvim"
    cp "$ROOT/manifests/languages.json" "$testdir/config/dotfiles/"
    if [ "$PLATFORM" = macos ]; then cp -cR "$DATA/nvim" "$testdir/data/nvim"; else cp -R "$DATA/nvim" "$testdir/data/nvim"; fi
    for profile in development minimal; do
        DOTFILES_PROFILE="$profile" XDG_CONFIG_HOME="$testdir/config" XDG_DATA_HOME="$testdir/data" XDG_STATE_HOME="$testdir/state" XDG_CACHE_HOME="$testdir/cache" nvim --headless "+luafile $ROOT/tests/nvim/smoke.lua" +qa!
        printf '[OK] Neovim %s smoke test\n' "$profile"
    done
else skip 'No installed Neovim plugins; full startup test not verified'; fi
# The tmux server is independent of the user's live sessions.
socket="dotfiles-test-$$"
if tmux -L "$socket" -f "$ROOT/home/dot_config/tmux/tmux.conf" new-session -d 2>"$testdir/tmux-error"; then
    test "$(tmux -L "$socket" show-options -gv prefix)" = C-g
    test "$(tmux -L "$socket" show-options -gv default-terminal)" = tmux-256color
    tmux -L "$socket" kill-server
    printf '[OK] tmux configuration\n'
elif grep -qi 'operation not permitted' "$testdir/tmux-error"; then skip 'tmux socket unavailable in sandbox'
else cat "$testdir/tmux-error"; exit 1; fi
printf 'Available tests passed. Skipped checks are listed above.\n'
