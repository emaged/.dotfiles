# Dotfiles

Personal development environment and desktop configuration.

## Installation

Clone into `~/.dotfiles` and initialize the Neovim submodule.

```sh
git clone git@github.com:emaged/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
git submodule update --init --recursive
```

### Bootstrap

Choose the installer matching the target system.

| Platform | Preview |
| --- | --- |
| Omarchy | `bash bootstrap/omarchy/install.sh --dry-run` |
| Ubuntu | `bash bootstrap/ubuntu/install.sh --dry-run` |
| WSL | `bash bootstrap/wsl/install.sh --dry-run` |
| Windows 11 | `.\bootstrap\windows\install.ps1 -DryRun` |

Remove the preview flag to install.
See the [bootstrap guide](bootstrap/README.md) for requirements,
individual modules and optional setup.

### Link configurations

On Linux, use GNU Stow from the repository root. Preview the links first.

```sh
stow -nv -t "$HOME" aliases bin zsh tmux tmux-sessionizer starship
```

Review any conflicts before linking the packages.

```sh
stow -v -t "$HOME" aliases bin zsh tmux tmux-sessionizer starship
```

| Package | Purpose |
| --- | --- |
| `mise` | Omarchy runtime configuration and Node package hook |
| `mise-ubuntu` | Alternative Ubuntu runtime configuration |
| `nvim` | Primary Neovim submodule and alternative configurations |
| `hypr` | Custom Hyprland bindings and input settings |
| `ssh` | Shared SSH agent routing |
| `ssh-omarchy` | Laptop SSH configuration |
| `ssh-devtop` | Desktop SSH configuration |

Choose one mise package. For SSH routing, link `ssh` and one host package.

See the [SSH guide](ssh/README.md) and
[Omarchy theme integration](omarchy/README.md) for additional setup.

After linking tmux, start tmux and press `Ctrl-Space` followed by uppercase
`I` to install the remaining TPM plugins.

## Maintenance

Run `update-dev --dry-run` to preview development tool updates.
See the [scripts guide](bin/.local/scripts/README.md) for details.
