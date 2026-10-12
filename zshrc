# Prompt startup (keep first).
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Plugins installed by bootstrap-zsh-plugins.
source_if_exists() {
  [[ -r "$1" ]] && source "$1"
}

ZSH_DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/zsh"
ZSH_PLUGIN_DIR="$ZSH_DATA_DIR/plugins"
ZSH_COMPLETION_DIR="$ZSH_DATA_DIR/completions"

source_plugin() {
  source_if_exists "$ZSH_PLUGIN_DIR/$1/$2"
}

# Completion and command integrations.
fpath=(
  "$ZSH_COMPLETION_DIR"
  "$ZSH_PLUGIN_DIR/zsh-completions/src"
  $fpath
)

# Case-insensitive and partial-word completion matching.
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'

autoload -Uz compinit && compinit

(( $+commands[zoxide] )) && eval "$(zoxide init zsh --cmd j)"

# Theme and interactive plugins.
source_plugin powerlevel10k powerlevel10k.zsh-theme
source_if_exists ~/.p10k.zsh

# Tab completion UI, loaded after compinit.
if (( $+commands[fzf] )); then
  source_plugin fzf-tab fzf-tab.zsh
fi

source_plugin zsh-autosuggestions zsh-autosuggestions.zsh

# fzf key bindings and shell completion.
(( $+commands[fzf] )) && source <(fzf --zsh)

# Syntax highlighting should be loaded after other interactive widgets.
source_plugin zsh-syntax-highlighting zsh-syntax-highlighting.zsh

# History and line editing.
HISTORY_IGNORE='(clear|history|exit|q|pwd|bg|fg|c|* --help)'
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt share_history

bindkey -v

# Aliases and functions.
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

alias tp='trash'

# Tools & Dev
alias cr='codex resume'
alias cgb='cargo build'
alias cgr='cargo run'
alias cgt='cargo test'
alias c='codex'
alias f='fzf'
alias b='bat'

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
