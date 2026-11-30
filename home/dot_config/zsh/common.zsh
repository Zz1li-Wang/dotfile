# Shared interactive Zsh settings; plugins are restored by make sync.
[[ -o interactive ]] || return
typeset -g DOTFILE_ZSH_DIR="${${(%):-%x}:A:h}"
typeset -g DOTFILE_PLUGIN_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/dotfile/plugins"
typeset -U path fpath

if [[ $OSTYPE == darwin* ]]; then
  source "$DOTFILE_ZSH_DIR/macos.zsh"
else
  source "$DOTFILE_ZSH_DIR/linux.zsh"
fi
for _dotfile_bin in "$HOME/.local/bin" "$HOME/.cargo/bin" "$HOME/go/bin"; do
  [[ -d $_dotfile_bin ]] && path=("$_dotfile_bin" $path)
done
unset _dotfile_bin

HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt append_history inc_append_history extended_history
setopt hist_ignore_all_dups hist_find_no_dups hist_reduce_blanks
unsetopt flowcontrol
bindkey -e

# 先注册补全，再加载 fzf-tab；保留原生 SSH 补全对 Host 别名的支持。
fpath=("$DOTFILE_PLUGIN_DIR/zsh-completions/src" $fpath)
[[ -d $HOME/.docker/completions ]] && fpath=("$HOME/.docker/completions" $fpath)
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
_dotfile_dump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-$ZSH_VERSION"
autoload -Uz compinit
setopt extended_glob
if [[ -n $_dotfile_dump(#qN.mh-24) ]]; then
  compinit -C -d "$_dotfile_dump"
else
  compinit -d "$_dotfile_dump"
fi
unset _dotfile_dump
zstyle ':completion:*' menu no
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':fzf-tab:*' switch-group '[' ']'
zstyle ':fzf-tab:*' use-fzf-default-opts yes

# 机器专属设置不进入仓库；首次安装将原 ~/.zshrc 保存在这里。
[[ -r $HOME/.zshrc.local ]] && source "$HOME/.zshrc.local"
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if (( ! ${+functions[nvm]} )) && [[ -s $NVM_DIR/nvm.sh ]]; then
  source "$NVM_DIR/nvm.sh"
fi
# 系统登录 PATH 初始化和工具管理器不应挤掉已激活的 Python 环境。
if [[ -n $VIRTUAL_ENV && -d $VIRTUAL_ENV/bin ]]; then
  path=("$VIRTUAL_ENV/bin" $path)
elif [[ -n $CONDA_PREFIX && -d $CONDA_PREFIX/bin ]]; then
  path=("$CONDA_PREFIX/bin" $path)
elif [[ -d ${DEFAULT_PYTHON_ENV:-$HOME/.venvs/default-python}/bin ]]; then
  path=("${DEFAULT_PYTHON_ENV:-$HOME/.venvs/default-python}/bin" $path)
fi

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

source "$DOTFILE_ZSH_DIR/aliases.zsh"

source "$DOTFILE_ZSH_DIR/plugins/sudo.zsh"
if (( $+commands[tmux] && $+commands[fzf] )); then
  source "$DOTFILE_ZSH_DIR/fzf-tmux-cd.zsh"
fi

[[ -r $DOTFILE_PLUGIN_DIR/fzf-tab/fzf-tab.plugin.zsh ]] && source "$DOTFILE_PLUGIN_DIR/fzf-tab/fzf-tab.plugin.zsh"
[[ -r $DOTFILE_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && source "$DOTFILE_PLUGIN_DIR/zsh-autosuggestions/zsh-autosuggestions.zsh"
[[ -r $DOTFILE_PLUGIN_DIR/zsh-history-substring-search/zsh-history-substring-search.zsh ]] && source "$DOTFILE_PLUGIN_DIR/zsh-history-substring-search/zsh-history-substring-search.zsh"
if (( ${+widgets[history-substring-search-up]} )); then
  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
  bindkey '^[OA' history-substring-search-up
  bindkey '^[OB' history-substring-search-down
fi

typeset -g POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
typeset -g POWERLEVEL9K_INSTANT_PROMPT=off
typeset -g GITSTATUS_AUTO_INSTALL=0
if [[ -t 0 && -t 1 && -r $DOTFILE_PLUGIN_DIR/powerlevel10k/powerlevel10k.zsh-theme ]]; then
  source "$DOTFILE_PLUGIN_DIR/powerlevel10k/powerlevel10k.zsh-theme"
  source "$DOTFILE_ZSH_DIR/.p10k.zsh"
  typeset -g POWERLEVEL9K_INSTANT_PROMPT=off
fi
# 语法高亮放在所有 widget 之后。
if [[ -r $DOTFILE_PLUGIN_DIR/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh ]]; then
  typeset -g FAST_WORK_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/fsh"
  mkdir -p "$FAST_WORK_DIR"
  # 上游首次加载会下载这个文件；仓库已附带同一文件，直接使用本地副本。
  if [[ -f $FAST_WORK_DIR/secondary_theme.zsh ]] || cp "$DOTFILE_PLUGIN_DIR/fast-syntax-highlighting/share/free_theme.zsh" "$FAST_WORK_DIR/secondary_theme.zsh"; then
    source "$DOTFILE_PLUGIN_DIR/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"
  fi
fi

true
