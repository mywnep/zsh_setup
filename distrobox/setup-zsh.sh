#!/bin/sh

set -eu

link_host_dir()
{
    src=$1
    dest=$2
    if [ -d "$src" ] && [ ! -e "$dest" ] && [ ! -L "$dest" ]; then
        mkdir -p "${dest%/*}"
        ln -sT "$src" "$dest"
    fi
}

# Seed each container once so local edits survive restarts.
host_home=$1
for file in .zshrc .p10k.zsh; do
    if [ -f "$host_home/$file" ] && [ ! -e "$HOME/$file" ] && [ ! -L "$HOME/$file" ]; then
        cp "$host_home/$file" "$HOME/$file"
    fi
done

link_host_dir "$host_home/.local/share/zsh/plugins" "${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins"
link_host_dir "$host_home/.cache/gitstatus" "${GITSTATUS_CACHE_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/gitstatus}"
