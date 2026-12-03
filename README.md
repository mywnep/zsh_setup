# zsh_setup

Personal Zsh configuration for Linux hosts, Distrobox containers and SSH
sessions.

## Install

```sh
./install-zsh
```

This installs `~/.zshrc` and the plugins under
`${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins`.
Setup runs Powerlevel10k’s gitstatusd installer with its GitHub download routed
through `v6.gh-proxy.com`.
Run `./install-zsh --with-zprofile` to also install the macOS login configuration
as `~/.zprofile`.

Run `./bootstrap-zsh-plugins` from the repository to update plugins.

## Distrobox

Each container should run `bootstrap-zsh-plugins` as its normal user. Do not
copy the host's `.local/share/zsh` directory into a relocated container home;
that can damage ownership, executable bits and symbolic links.

Install the tracked Distrobox configuration with:

```sh
./install-distrobox
```

It uses Arch Linux as the default image, stores relocated container homes under
`~/.local/share/distrobox`, configures regional package mirrors, synchronizes
the host's Zsh files and bootstraps plugins separately inside each container.
