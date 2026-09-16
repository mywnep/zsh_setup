# /---- Environment -------------------------------------------------------------
# Session environment initialized by login shells.

# Default editor for CLI tools.
export EDITOR="nvim"

# User-local command paths, de-duplicated by zsh.
typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/.cargo/bin" $path)
export PATH

# Use Chinese messages and mainland-China regional formats in niri. Other
# login sessions inherit the global English locale from /etc/locale.conf.
if [[ ${XDG_SESSION_DESKTOP-} == niri ]]; then
    export LANG=zh_CN.UTF-8
    export LANGUAGE=zh_CN:en_US
    export LC_ADDRESS=zh_CN.UTF-8
    export LC_IDENTIFICATION=zh_CN.UTF-8
    export LC_MEASUREMENT=zh_CN.UTF-8
    export LC_MONETARY=zh_CN.UTF-8
    export LC_NAME=zh_CN.UTF-8
    export LC_NUMERIC=zh_CN.UTF-8
    export LC_PAPER=zh_CN.UTF-8
    export LC_TELEPHONE=zh_CN.UTF-8
    export LC_TIME=zh_CN.UTF-8
fi
