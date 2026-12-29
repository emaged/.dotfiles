# tmux-sessionizer

Run `tmux-sessionizer` to pick a project directory or an existing tmux session
with fzf. You can also pass a directory or an exact session name.

```sh
tmux-sessionizer ~/Dropbox/projects/my-app
tmux-sessionizer -s 0
tmux-sessionizer -s 1 --vsplit
```

The picker reuses the session whose starting directory matches the project.
New sessions use the directory name, adding the parent and then a number if
needed. For example, two projects named `api` can open as `api` and `work-api`.

## Commands and shortcuts

Configure search paths and commands in
`${XDG_CONFIG_HOME:-$HOME/.config}/tmux-sessionizer/tmux-sessionizer.conf`.
Each array entry is one command, numbered from zero.

```bash
TS_SESSION_COMMANDS=("python manage.py runserver" "npm run dev")
TS_LOG=file  # Use echo for terminal output or leave unset to disable logging.
```

In Zsh, press **Alt-F** in insert or normal mode to open the picker.
In tmux, press **Ctrl-Space**, then **Alt-F**. These Zsh normal-mode shortcuts
use the [checked-in configuration](../../../tmux-sessionizer/.config/tmux-sessionizer/tmux-sessionizer.conf).

| Shortcut | Command index | Action |
| --- | --- | --- |
| Alt-L | 0 | Run the Django development server |
| Alt-O | 1 | Run http-server |
| Alt-P | 2 | Run BrowserSync |
| Alt-R | 3 | Run `npm run dev` |

`-s` starts a command in the current session or selects its existing window.
The first choice is window 6 plus the command index. If that slot is occupied,
tmux picks a free one. Renaming or renumbering a window keeps its command
association. Closing it lets the next invocation start the command again.

Use `--vsplit` for side-by-side panes or `--hsplit` for stacked panes.
Only the global configuration and optional `~/.tmux-sessionizer` startup
hook are loaded. The hook runs when a project session is created.

# Development environment updates

Run `update-dev` as your normal user, primarily on Omarchy. It also supports
the user tools installed by the Ubuntu bootstrap.

```sh
update-dev --dry-run
update-dev
update-dev cargo pipx npm
```

The dry run prints commands and checks local tool availability/package ownership
and the current npm global prefix. It resolves the same npm executable as a real
run; a later mise upgrade may change that path.
It does not contact registries, check available versions, or run updaters.

Supported components: `zinit`, `mise`, `rustup`, `cargo`, `pipx`, `uv`, `npm`,
and `starship`. Missing tools are skipped. Steps run sequentially;
failures are reported at the end and produce a nonzero exit status. A failure
does not prevent independent components from updating.

- System-owned binaries use your normal OS update process. The script detects
  pacman and dpkg ownership. The standalone Starship step below can request sudo.
- mise runs from your home directory so the invoking project's configuration
  is not selected. It respects configured versions and keeps old runtimes:
  pipx environments and other tools may still reference their paths. A `latest`
  constraint can include major releases. A failed mise self-update is reported
  but does not prevent its installed version from updating tools.
- On Omarchy, the home mise Node postinstall hook installs the ten bootstrap
  npm packages into each new Node runtime, including direct mise upgrades.
- Before mise updates, npm globals are recorded. If the global prefix changes,
  registry packages are installed at their previous versions in the new prefix.
  npm itself is supplied by the Node installation and is not migrated.
  Linked/local/Git packages or a broken npm inventory stop the mise step for
  manual handling. Migration also happens when only the `mise` component is
  selected. System-owned or unwritable source prefixes are skipped. A migration
  into a protected destination fails and retains the previous packages.
- The npm component runs `npm update -g` using the home-level mise Node when
  available. This follows npm's normal update rules, rather than reinstalling
  every package with an explicit `@latest` request. The global prefix and any
  existing `bin`, `lib`, and `lib/node_modules` directories must be user-owned and
  writable; system prefixes are skipped.
- Python updates cover pipx tools (including injected packages) and uv tools.
  They do not update system Python packages or project virtual environments.
- mise-managed uv binaries and shims are updated by the `mise` component; system
  uv binaries use the OS updater. Other uv installations attempt self-update
  with shell profile changes disabled. uv's specific unsupported-installation
  error is a skip; other failures are reported. uv tools are still updated in
  either case. Dry runs label this self-update as conditional without probing it.
- Zinit is loaded directly without sourcing `.zshrc`. Set `ZINIT_HOME` to its
  parent directory if it is outside the usual locations (for example,
  `ZINIT_HOME="$HOME/.local/share/zinit"`). Its self-update changelog does not
  open a pager.
- Cargo updates require the bootstrap's existing `cargo-update` installation.
  Compilation can take time. Rust toolchains are updated only if rustup exists.
- Default runs include Starship only when its active binary is a standalone
  executable in `~/.local/bin` or `/usr/local/bin`. An explicit
  `update-dev starship` reports when the system package manager owns it.
  Standalone updates use the official installer. If updating
  `/usr/local/bin/starship` requires administrator
  access, the script asks before downloading, stages the binary as your user,
  and uses `sudo install` for the final copy. Declining or running without an
  interactive terminal skips that update. System packages and other installation methods are skipped.
- Neovim/Mason/Treesitter and tmux plugins, pinned themes, and project dependency
  updates remain manual in this first version.

Open a new shell after runtime upgrades to refresh your active tool paths.
