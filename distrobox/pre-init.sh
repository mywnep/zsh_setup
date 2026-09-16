#!/bin/sh

# Configure package mirrors before Distrobox installs its base packages.
set -eu

write_arch_mirrors()
{
    cat > /etc/pacman.d/mirrorlist <<'EOF'
Server = https://mirrors.tuna.tsinghua.edu.cn/archlinux/$repo/os/$arch
Server = https://mirrors.bfsu.edu.cn/archlinux/$repo/os/$arch
Server = https://mirrors.aliyun.com/archlinux/$repo/os/$arch
Server = https://mirrors.ustc.edu.cn/archlinux/$repo/os/$arch
EOF
}

write_cachyos_mirrors()
{
    # Prefer USTC because the NJU node can lag behind upstream synchronization.
    for list in /etc/pacman.d/cachyos*-mirrorlist
    do
        [ -e "$list" ] || continue
        case $list in
            *-v3-*) mirror_arch='$arch_v3' ;;
            *-v4-*) mirror_arch='$arch_v4' ;;
            *)      mirror_arch='$arch' ;;
        esac
        printf 'Server = https://mirrors.ustc.edu.cn/cachyos/repo/%s/$repo\n' \
            "$mirror_arch" > "$list"
    done
}

rewrite_debian_sources()
{
    for source_file in \
        /etc/apt/sources.list \
        /etc/apt/sources.list.d/*.list \
        /etc/apt/sources.list.d/*.sources
    do
        [ -f "$source_file" ] || continue
        sed -Ei \
            's#https?://[^[:space:]]+/debian([/[:space:]]|$)#http://mirrors.tuna.tsinghua.edu.cn/debian\1#g' \
            "$source_file"
    done
}

rewrite_ubuntu_sources()
{
    for source_file in \
        /etc/apt/sources.list \
        /etc/apt/sources.list.d/*.list \
        /etc/apt/sources.list.d/*.sources
    do
        [ -f "$source_file" ] || continue
        sed -Ei \
            -e 's#https?://([^/]+\.)?archive\.ubuntu\.com/ubuntu#http://mirrors.tuna.tsinghua.edu.cn/ubuntu#g' \
            -e 's#https?://mirrors\.tuna\.tsinghua\.edu\.cn/ubuntu#http://mirrors.tuna.tsinghua.edu.cn/ubuntu#g' \
            -e 's#https?://ports\.ubuntu\.com/ubuntu-ports#http://mirrors.tuna.tsinghua.edu.cn/ubuntu-ports#g' \
            "$source_file"
    done
}

os_id=
os_like=
if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    os_id=${ID:-}
    os_like=${ID_LIKE:-}
fi

case $os_id in
    cachyos)
        write_arch_mirrors
        write_cachyos_mirrors
        ;;
    arch)
        write_arch_mirrors
        ;;
    debian)
        # Keep security.debian.org for timely security updates.
        rewrite_debian_sources
        ;;
    ubuntu)
        # Keep security.ubuntu.com for timely security updates.
        rewrite_ubuntu_sources
        ;;
    *)
        case " $os_like " in
            *' arch '*)
                write_arch_mirrors
                ;;
            *' ubuntu '*)
                rewrite_ubuntu_sources
                ;;
            *' debian '*)
                rewrite_debian_sources
                ;;
        esac
        ;;
esac
