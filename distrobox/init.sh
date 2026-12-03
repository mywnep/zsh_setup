#!/bin/sh

# A custom container HOME is used, while the host HOME remains available at
# $DISTROBOX_HOST_HOME. Refresh the requested zsh files on every start.
set -eu

# CA certificates are available after the base-package stage, so APT mirrors
# can now be switched from their bootstrap HTTP URLs to HTTPS.
for source_file in \
    /etc/apt/sources.list \
    /etc/apt/sources.list.d/*.list \
    /etc/apt/sources.list.d/*.sources
do
    [ -f "$source_file" ] || continue
    sed -Ei \
        's#http://mirrors\.tuna\.tsinghua\.edu\.cn/(debian|ubuntu)#https://mirrors.tuna.tsinghua.edu.cn/\1#g' \
        "$source_file"
done

host_home=${DISTROBOX_HOST_HOME:-}
[ -n "$host_home" ] || exit 0

for file in .zprofile .zshrc .p10k.zsh; do
    if [ -f "$host_home/$file" ]; then
        cp -fp "$host_home/$file" "$HOME/$file"
    fi
done

bootstrap=$host_home/.config/distrobox/bootstrap-zsh-plugins
zsh_data=$HOME/.local/share/zsh

if [ -x "$bootstrap" ] &&
    { [ ! -d "$zsh_data/plugins/powerlevel10k/.git" ] ||
      [ ! -d "$zsh_data/plugins/F-Sy-H/.git" ]; }
then
    container_user=$(stat -c %U "$HOME")
    if ! su -s /bin/sh -c "$bootstrap" "$container_user"; then
        printf 'warning: zsh bootstrap failed; retry it after entering the container\n' >&2
    fi
fi
