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
