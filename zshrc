# /---- [1] Prelude (Instant Prompt) -------------------------------------------
# Keep this at the top so Powerlevel10k can render the prompt early.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Marker shown when command output does not end with a newline.
PROMPT_EOL_MARK='⏎'

# /---- [2] Source Helpers ------------------------------------------------------
# Source a readable file and otherwise stay quiet.
source_if_exists() {
  [[ -r "$1" ]] && source "$1"
}

# Plugins and generated completions are installed by ./bootstrap-zsh-plugins.
ZSH_DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/zsh"
ZSH_PLUGIN_DIR="$ZSH_DATA_DIR/plugins"
ZSH_COMPLETION_DIR="$ZSH_DATA_DIR/completions"

source_plugin() {
  local name="$1" entry="$2"
  local dir="$ZSH_PLUGIN_DIR/$name"

  source_if_exists "$dir/$entry"
}

# /---- [3] Completion Initialization ------------------------------------------
# Extra completion definitions installed by ./bootstrap-zsh-plugins.
fpath=(
  "$ZSH_COMPLETION_DIR"
  "$ZSH_PLUGIN_DIR/zsh-completions/src"
  $fpath
)

# Case-insensitive and partial-word completion matching.
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'

# Initialize zsh's completion system before loading completion providers.
autoload -Uz compinit && compinit

# Optional command integrations. zsh's command table keeps absent tools cheap.
(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd j)"
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

# /---- [4] Theme & Plugins -----------------------------------------------------
# Prompt theme.
source_plugin powerlevel10k \
  powerlevel10k.zsh-theme
source_if_exists ~/.p10k.zsh

# Show the session source, running command and directory in the terminal title.
# Compute the label once; prompt updates then use only zsh builtins.
autoload -Uz add-zsh-hook
if [[ -n "${CONTAINER_ID:-}" ]]; then
  typeset -g TERMINAL_CONTEXT="${CONTAINER_ID}@${(%):-%m}"
elif [[ -n "${SSH_CONNECTION:-}" ]]; then
  typeset -g TERMINAL_CONTEXT="ssh:${(%):-%m}"
else
  typeset -g TERMINAL_CONTEXT="${(%):-%m}"
fi

update_terminal_title() {
  printf '\e]0;%s · zsh · ' "$TERMINAL_CONTEXT"
  print -Pn '%~\a'
}
update_terminal_title_for_command() {
  local command_name="${1%%[[:space:]]*}"
  [[ -n "$command_name" ]] || command_name=zsh

  printf '\e]0;%s · %s · ' "$TERMINAL_CONTEXT" "${command_name:t}"
  print -Pn '%~\a'
}
add-zsh-hook precmd update_terminal_title
add-zsh-hook preexec update_terminal_title_for_command

# Tab completion UI, loaded after compinit.
if (( $+commands[fzf] )); then
  source_plugin fzf-tab \
    fzf-tab.zsh
fi

# Interactive command-line helpers.
source_plugin zsh-autosuggestions \
  zsh-autosuggestions.zsh

# fzf key bindings and shell completion.
(( $+commands[fzf] )) && source <(fzf --zsh)

# Syntax highlighting should be loaded after other interactive widgets.
source_plugin zsh-syntax-highlighting \
  zsh-syntax-highlighting.zsh

# /---- [5] Shell Options & History --------------------------------------------
# Ignore low-value commands in interactive history.
HISTORY_IGNORE='(clear|history|exit|q|pwd|bg|fg|c|* --help)'
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt share_history

# Vi keymap for line editing.
bindkey -v

# /---- [6] Aliases & Functions ------------------------------------------------
# Editor & Files
alias v='nvim'
if (( $+commands[eza] )); then
  alias l='eza -lA'
  alias ls='eza'
else
  alias l='ls -lAF'
fi

# Debian uses different executable names for bat and fd.
(( ! $+commands[bat] && $+commands[batcat] )) && alias bat='batcat'
(( ! $+commands[fd] && $+commands[fdfind] )) && alias fd='fdfind'

alias tp='trash-put'
alias tl='trash-list'

# Package Manager
alias p='paru'
alias pt='pactree'

# Tools & Dev
alias cr='codex resume'
alias cgb='cargo build'
alias cgr='cargo run'
alias cgt='cargo test'
alias c='codex'
alias f='fzf'
alias b='bat'
alias o='xdg-open'
alias ds='distrobox'
alias pd='podman'
alias h='herdr'
alias start='niri msg action spawn-sh --'

# git
alias gc='git clone'
alias lg='lazygit'

# Launch yazi and cd to its final directory.
function y() {
  local tmp="$(mktemp -t 'yazi-cwd.XXXXXX')" cwd
  yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd < "$tmp"
  rm -f -- "$tmp"

  [[ -n "$cwd" && "$cwd" != "$PWD" ]] || return
  if (( $+functions[j] || $+commands[j] )); then
    j "$cwd"
  else
    cd "$cwd"
  fi
}

# Search and install Arch packages with paru and fzf.
function pc() {
  paru -Slq | awk '!x[$0]++' |
  fzf --multi \
    --preview 'paru -Si {1}' \
    --height=80% --layout=reverse \
    | xargs -ro paru -S
}
