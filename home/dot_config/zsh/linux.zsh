alias ls='ls --color=auto'
alias ll='ls -lh --color=auto'
alias la='ls -lah --color=auto'
(( $+commands[fdfind] && ! $+commands[fd] )) && alias fd=fdfind
(( $+commands[batcat] && ! $+commands[bat] )) && alias bat=batcat
open_ex() { xdg-open "${1:-.}"; }
