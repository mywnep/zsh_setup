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

Set up Zsh on the host first. Run this command on the host to install or
refresh the Distrobox configuration.

```sh
./install-distrobox
```

The default image is Arch Linux. Container homes live under
`~/.local/share/distrobox`. The pre-init and init hooks configure regional
package mirrors.

On startup, `setup-zsh.sh` copies the host's `.zshrc` and `.p10k.zsh` only
if missing in the container. Local edits survive restarts. The container's
`.zprofile` and history stay independent.

The container links its Zsh plugins and gitstatus cache to
`$DISTROBOX_HOST_HOME/.local/share/zsh/plugins` and
`$DISTROBOX_HOST_HOME/.cache/gitstatus`. Update plugins on the host with
`./bootstrap-zsh-plugins`. Changes through these links also affect the host.

The hook creates each link only when the host directory exists and the
container path is free. Existing directories, files and symlinks stay intact.
