#!/bin/sh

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

# Run all Zsh setup as the owner of the container home.
[ -n "${DISTROBOX_HOST_HOME:-}" ] || exit 0
container_user=$(stat -c %U "$HOME")
if ! su -s /bin/sh "$container_user" "${0%/*}/setup-zsh.sh" "$DISTROBOX_HOST_HOME"; then
    printf 'warning: container Zsh setup failed\n' >&2
fi
