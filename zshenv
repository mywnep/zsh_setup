# Available to non-interactive SSH/Mosh sessions.
typeset -U path PATH
# subsititute tar using guntar
path=(/opt/homebrew/bin $path)
export PATH

export LC_CTYPE="${LC_CTYPE:-en_US.UTF-8}"
