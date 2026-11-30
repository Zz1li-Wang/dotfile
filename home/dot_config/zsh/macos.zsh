# Homebrew: Apple Silicon and Intel.
if [[ -d /opt/homebrew/bin ]]; then
  path=(/opt/homebrew/bin /opt/homebrew/sbin $path)
  fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
elif [[ -d /usr/local/Homebrew ]]; then
  path=(/usr/local/bin /usr/local/sbin $path)
  fpath=(/usr/local/share/zsh/site-functions $fpath)
fi

alias ls='ls -G'
alias ll='ls -lhG'
alias la='ls -lahG'
open_ex() { open "${1:-.}"; }
