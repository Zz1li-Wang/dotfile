# macOS 交互终端入口；插件由 install_macos.sh 安装，启动时不联网。
[[ -o interactive ]] || return
typeset -g DOTFILE_ZSH_DIR="${${(%):-%x}:A:h}"
typeset -g DOTFILE_PLUGIN_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/dotfile/plugins"
typeset -U path fpath

# Homebrew 同时兼容 Apple Silicon 和 Intel；不覆盖项目虚拟环境。
if [[ -d /opt/homebrew/bin ]]; then
  path=(/opt/homebrew/bin /opt/homebrew/sbin $path)
  fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
elif [[ -d /usr/local/Homebrew ]]; then
  path=(/usr/local/bin /usr/local/sbin $path)
  fpath=(/usr/local/share/zsh/site-functions $fpath)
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
autoload -Uz compinit
compinit -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-$ZSH_VERSION"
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
if (( $+commands[fd] )); then
  export FZF_DEFAULT_COMMAND='fd --type file --follow --hidden --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND='fd --type directory --follow --hidden --exclude .git'
fi
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

alias ls='ls -G'
alias ll='ls -lhG'
alias la='ls -lahG'
alias cls='clear'
alias g='git'
alias ga='git add'
alias gst='git status'
alias gco='git checkout'
alias gp='git push'
alias gl='git pull'
alias gcmsg='git commit -m'
alias glog='git log --oneline --decorate --graph'
(( $+commands[bat] )) && alias fzfp='fzf --preview "bat --color=always --style=numbers -- {}"'
(( $+commands[nvim] )) && alias vim='nvim'
(( $+commands[lazygit] )) && alias lg='lazygit'
(( $+commands[nvim] )) && alias ng='nvim +Neogit'
(( $+commands[tmux-sessionizer] )) && alias ts='tmux-sessionizer'
open_ex() { open "${1:-.}"; }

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
