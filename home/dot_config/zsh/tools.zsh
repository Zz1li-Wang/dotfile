if [[ -t 0 && -t 1 ]] && (( $+commands[fzf] )); then
  source <(fzf --zsh)
  source "$DOTFILE_ZSH_DIR/fzf-theme.zsh"
fi
if (( $+commands[fd] || $+commands[fdfind] )); then
  _fd=fd
  (( $+commands[fd] )) || _fd=fdfind
  export FZF_DEFAULT_COMMAND="$_fd --type file --follow --hidden --exclude .git"
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND="$_fd --type directory --follow --hidden --exclude .git"
  unset _fd
fi
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
