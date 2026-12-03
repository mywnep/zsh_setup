# Homebrew and mirrors.
export HOMEBREW_API_DOMAIN="https://mirror.nyist.edu.cn/homebrew-bottles/api"
export HOMEBREW_BOTTLE_DOMAIN="https://mirror.nyist.edu.cn/homebrew-bottles"
export HOMEBREW_BREW_GIT_REMOTE="https://mirror.nyist.edu.cn/git/homebrew/brew.git"
eval "$(/opt/homebrew/bin/brew shellenv zsh)"

path=("$HOME/.local/bin" "$HOME/.cargo/bin" /opt/homebrew/opt/gnu-tar/libexec/gnubin $path)
