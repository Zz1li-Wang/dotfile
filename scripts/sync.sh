#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

while IFS=$'\t' read -r kind name url commit; do
    [[ "$kind" != \#* && -n "$kind" ]] || continue
    case "$kind" in
        zsh) dir="$DATA/dotfile/plugins/$name";;
        tmux) dir="$HOME/.config/tmux/plugins/$name";;
    esac
    restore_git "$dir" "$url" "$commit" </dev/null
done < "$ROOT/manifests/plugins.lock"
lazy_commit=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["lazy.nvim"]["commit"])' "$ROOT/home/dot_config/nvim/lazy-lock.json")
restore_git "$DATA/nvim/lazy/lazy.nvim" https://github.com/folke/lazy.nvim.git "$lazy_commit"
lock="$HOME/.config/nvim/lazy-lock.json"
saved=$(mktemp)
cp "$lock" "$saved"
trap 'cp "$saved" "$lock"; rm -f "$saved"' EXIT
for attempt in 1 2 3; do
    if python3 "$ROOT/scripts/check-lock.py"; then break; fi
    DOTFILES_SYNC=1 nvim --headless '+Lazy! restore' +qa || true
    cp "$saved" "$lock"
    [ "$attempt" -eq 3 ] || sleep "$attempt"
done
cp "$saved" "$lock"
python3 "$ROOT/scripts/check-lock.py"
# Download only during explicit sync. Verify release checksum and normalize
# the version marker so Blink can load the same binary with downloads disabled.
if ! python3 "$ROOT/scripts/check-blink.py" --prepare; then
    DOTFILES_SYNC=1 nvim --headless '+lua require("lazy").load({plugins={"blink_cmp"}}); if not vim.wait(60000, function() return require("blink.cmp.fuzzy").implementation_type == "rust" end, 100) then vim.cmd.cquit() end' +qa
    python3 "$ROOT/scripts/check-blink.py" --prepare
fi
env -u DOTFILES_SYNC nvim --headless '+lua require("lazy").load({plugins={"blink_cmp"}}); if not vim.wait(5000, function() return require("blink.cmp.fuzzy").implementation_type == "rust" end, 100) then vim.cmd.cquit() end' +qa
if [ "$DOTFILES_PROFILE" != minimal ]; then
    DOTFILES_SYNC=1 nvim --headless "+lua local ok,err=pcall(require('config.languages').sync); if not ok then print(err); vim.cmd.cquit() end" +qa
fi
undo_dir=$(nvim --headless -u NONE '+lua io.write(vim.fn.stdpath("state") .. "/undo")' +qa)
mkdir -p "$undo_dir"
if [ -d "$HOME/.vim/undodir" ]; then
    cp -n "$HOME/.vim/undodir/"* "$undo_dir/" 2>/dev/null || true
fi
