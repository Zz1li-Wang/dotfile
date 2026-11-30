#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
restore_git() {
    local dir=$1 url=$2 commit=$3
    if [ ! -d "$dir/.git" ] && [ ! -f "$dir/.git" ]; then
        [ ! -e "$dir" ] || { echo "Not a Git checkout: $dir" >&2; return 1; }
        mkdir -p "$(dirname "$dir")"
        git clone "$url" "$dir"
    fi
    [ -z "$(git -C "$dir" status --porcelain)" ] || { echo "Local changes: $dir" >&2; return 1; }
    [ "$(git -C "$dir" rev-parse HEAD)" != "$commit" ] || return 0
    git -C "$dir" cat-file -e "$commit^{commit}" 2>/dev/null || git -C "$dir" fetch origin "$commit"
    git -C "$dir" checkout --detach "$commit"
}
while IFS=$'\t' read -r kind name url commit; do
    [[ "$kind" != \#* && -n "$kind" ]] || continue
    case "$kind" in
        zsh) dir="$DATA/dotfile/plugins/$name";;
        tmux) dir="$HOME/.config/tmux/plugins/$name";;
    esac
    restore_git "$dir" "$url" "$commit"
done < "$ROOT/manifests/plugins.lock"
lazy_commit=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["lazy.nvim"]["commit"])' "$ROOT/home/dot_config/nvim/lazy-lock.json")
restore_git "$DATA/nvim/lazy/lazy.nvim" https://github.com/folke/lazy.nvim.git "$lazy_commit"
lock="$HOME/.config/nvim/lazy-lock.json"
saved=$(mktemp)
cp "$lock" "$saved"
trap 'cp "$saved" "$lock"; rm -f "$saved"' EXIT
DOTFILES_SYNC=1 nvim --headless '+Lazy! restore' +qa
cp "$saved" "$lock"
python3 "$ROOT/scripts/check-lock.py"
if [ "$DOTFILES_PROFILE" != minimal ]; then
    DOTFILES_SYNC=1 nvim --headless "+lua local ok,err=pcall(require('config.languages').sync); if not ok then print(err); vim.cmd.cquit() end" +qa
fi
undo_dir=$(nvim --headless -u NONE '+lua io.write(vim.fn.stdpath("state") .. "/undo")' +qa)
mkdir -p "$undo_dir"
if [ -d "$HOME/.vim/undodir" ]; then
    cp -n "$HOME/.vim/undodir/"* "$undo_dir/" 2>/dev/null || true
fi
