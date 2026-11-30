#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
strict="${DOTFILES_TEST_STRICT:-0}"
# Test servers must not inherit the caller's live tmux session or TPM path.
unset TMUX TMUX_PANE TMUX_PLUGIN_MANAGER_PATH
failed=0
test_rustup="${RUSTUP_HOME:-$HOME/.rustup}"
skip() { printf '[SKIP] %s\n' "$*"; [ "$strict" -eq 0 ]; }
for f in "$ROOT/bootstrap" "$ROOT"/scripts/*.sh "$ROOT"/tests/integration/*.sh; do bash -n "$f"; done
zsh -n "$ROOT/home/dot_zshrc"
while IFS= read -r f; do zsh -n "$f"; done < <(find "$ROOT/home/dot_config/zsh" -type f -name '*.zsh')
python3 "$ROOT/tests/shell/manifests.py"
test "$(detect_platform Darwin 23.0)" = macos
test "$(detect_platform Linux 6.8.0-generic)" = ubuntu
test "$(detect_platform Linux 5.15.167.4-microsoft-standard-WSL2)" = wsl
test "$(detect_platform Linux 6.1.0 Ubuntu)" = wsl
printf '[OK] Platform detection fixtures (including WSL)\n'
bash "$ROOT/tests/integration/backup.sh" "$ROOT"
bash "$ROOT/tests/integration/git-config.sh" "$ROOT"
bash "$ROOT/tests/integration/plugin-restore.sh" "$ROOT"
bash "$ROOT/tests/integration/blink-marker.sh" "$ROOT"
# Syntax-check without loading plugins or using the user's XDG data.
DOTFILES_TEST_ROOT="$ROOT" nvim --headless -u NONE '+lua local ok,err=pcall(function() for _,p in ipairs(vim.fn.glob(vim.env.DOTFILES_TEST_ROOT.."/home/dot_config/nvim/**/*.lua",false,true)) do assert(loadfile(p),p) end end); if not ok then print(err); vim.cmd.cquit() end' +qa
if command -v chezmoi >/dev/null; then bash "$ROOT/tests/integration/chezmoi.sh" "$ROOT"; else skip 'Chezmoi not installed; rendering/idempotence not verified'; fi
testdir=$(mktemp -d)
cleanup_testdir() {
    local attempt
    for attempt in 1 2 3; do
        rm -rf "$testdir" 2>/dev/null && return 0
        sleep 1
    done
    rm -rf "$testdir"
}
trap cleanup_testdir EXIT
mkdir -p "$testdir/home" "$testdir/zsh-home/.config" "$testdir/zsh-data/dotfile"
cp "$ROOT/home/dot_zshrc" "$testdir/zsh-home/.zshrc"
cp -R "$ROOT/home/dot_config/zsh" "$testdir/zsh-home/.config/zsh"
mv "$testdir/zsh-home/.config/zsh/dot_p10k.zsh" "$testdir/zsh-home/.config/zsh/.p10k.zsh"
printf 'export DOTFILES_LOCAL_TEST=1\n' > "$testdir/zsh-home/.zshrc.local"
if [ -d "$DATA/dotfile/plugins" ]; then
    cp -R "$DATA/dotfile/plugins" "$testdir/zsh-data/dotfile/plugins"
    HOME="$testdir/zsh-home" ZDOTDIR="$testdir/zsh-home" XDG_CONFIG_HOME="$testdir/zsh-home/.config" XDG_DATA_HOME="$testdir/zsh-data" XDG_CACHE_HOME="$testdir/zsh-cache" zsh -ic '[[ "$DOTFILES_LOCAL_TEST" = 1 ]] && (( $+aliases[g] ))'
    printf '[OK] Isolated Zsh startup and local override\n'
else
    skip 'No Zsh plugin data; interactive startup not verified'
fi
sed 's/{{ .wsl_distro | quote }}/"TestUbuntu"/g' "$ROOT/home/dot_wezterm.lua.tmpl" > "$testdir/wezterm.lua"
nvim --headless -u NONE "+lua if not loadfile('$testdir/wezterm.lua') then vim.cmd.cquit() end" +qa
if [ -d "$DATA/nvim/lazy/lazy.nvim" ]; then
    mkdir -p "$testdir/config/dotfiles" "$testdir/data" "$testdir/home"
    cp -R "$ROOT/home/dot_config/nvim" "$testdir/config/nvim"
    cp "$ROOT/manifests/languages.json" "$testdir/config/dotfiles/"
    if [ "$PLATFORM" = macos ]; then cp -cR "$DATA/nvim" "$testdir/data/nvim"; else cp -R "$DATA/nvim" "$testdir/data/nvim"; fi
    for profile in ${DOTFILES_TEST_PROFILE:-development minimal}; do
        HOME="$testdir/home" DOTFILES_PROFILE="$profile" XDG_CONFIG_HOME="$testdir/config" XDG_DATA_HOME="$testdir/data" XDG_STATE_HOME="$testdir/state" XDG_CACHE_HOME="$testdir/cache" DOTFILES_TEST_SCRIPT="$ROOT/tests/nvim/smoke.lua" nvim --headless '+lua dofile(vim.env.DOTFILES_TEST_SCRIPT)' +qa!
        printf '[OK] Neovim %s smoke test\n' "$profile"
        if ! HOME="$testdir/home" DOTFILES_PROFILE="$profile" XDG_CONFIG_HOME="$testdir/config" XDG_DATA_HOME="$testdir/data" python3 "$ROOT/scripts/check-lock.py"; then failed=1; fi
        if [ "$profile" = development ]; then
            HOME="$testdir/home" DOTFILES_PROFILE="$profile" XDG_CONFIG_HOME="$testdir/config" XDG_DATA_HOME="$testdir/data" XDG_STATE_HOME="$testdir/state" XDG_CACHE_HOME="$testdir/cache" RUSTUP_HOME="$test_rustup" CARGO_HOME="$testdir/cargo" DOTFILES_TEST_SCRIPT="$ROOT/tests/nvim/language-tools.lua" nvim --headless '+lua dofile(vim.env.DOTFILES_TEST_SCRIPT)' +qa!
            if ! HOME="$testdir/home" XDG_CONFIG_HOME="$testdir/config" XDG_DATA_HOME="$testdir/data" python3 "$ROOT/scripts/check-languages.py"; then failed=1; fi
            if ! HOME="$testdir/home" XDG_CONFIG_HOME="$testdir/config" XDG_DATA_HOME="$testdir/data" XDG_CACHE_HOME="$testdir/cache" XDG_STATE_HOME="$testdir/state" nvim --headless -u NONE -l "$ROOT/scripts/check-parsers.lua"; then
                printf '[FAIL] Parser revision drift; run make sync on a network-enabled machine\n'
                failed=1
            fi
        fi
    done
else skip 'No installed Neovim plugins; full startup test not verified'; fi
# The tmux server is independent of the user's live sessions.
socket="dotfiles-test-$$"
if HOME="$testdir/home" tmux -L "$socket" -f "$ROOT/home/dot_config/tmux/tmux.conf" new-session -d 2>"$testdir/tmux-error"; then
    test "$(tmux -L "$socket" show-options -gv prefix)" = C-g
    test "$(tmux -L "$socket" show-options -gv default-terminal)" = tmux-256color
    tmux -L "$socket" kill-server
    printf '[OK] tmux configuration\n'
    if [ -d "$testdir/data/nvim/lazy/lazy.nvim" ]; then
        HOME="$testdir/home" DOTFILES_PROFILE=minimal XDG_CONFIG_HOME="$testdir/config" XDG_DATA_HOME="$testdir/data" XDG_STATE_HOME="$testdir/state" XDG_CACHE_HOME="$testdir/cache" bash "$ROOT/tests/integration/fzf.sh"
    fi
elif grep -qi 'operation not permitted' "$testdir/tmux-error"; then skip 'tmux socket unavailable in sandbox'
else cat "$testdir/tmux-error"; exit 1; fi
if [ "$failed" -ne 0 ]; then printf 'Validation failed; see errors above.\n'; exit 1; fi
printf 'Available tests passed. Skipped checks are listed above.\n'
