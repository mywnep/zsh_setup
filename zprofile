# Login environment.
export EDITOR=nvim

# Homebrew and mirrors.
export HOMEBREW_ARTIFACT_DOMAIN="https://mirrors.ustc.edu.cn/homebrew-bottles"
export HOMEBREW_API_DOMAIN="https://mirrors.ustc.edu.cn/homebrew-bottles/api"
export HOMEBREW_BREW_GIT_REMOTE="https://mirrors.ustc.edu.cn/brew.git"
(( $+commands[brew] )) && eval "$(brew shellenv zsh)"

path=("$HOME/.local/bin" "$HOME/.cargo/bin" $path)

# Default language for login sessions.
export LANG=zh_CN.UTF-8

source ~/.orbstack/shell/init.zsh 2>/dev/null || :
