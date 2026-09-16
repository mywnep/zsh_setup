# zsh_setup

Personal Zsh configuration for Linux hosts, Distrobox containers and SSH
sessions.

## Install

```sh
./install-zsh
```

This installs `zshrc` and `zprofile` into the current home directory, then
installs the plugins and generates completions under
`${XDG_DATA_HOME:-$HOME/.local/share}/zsh`.

Run `bootstrap-zsh-plugins` again to update plugins or regenerate completions.
To add a generated completion, append a line such as this to the script:

```sh
generate_completion noctalia noctalia completions zsh
```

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
