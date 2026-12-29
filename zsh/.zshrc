# =========================================
#  .zshrc - Optimized and Organized
# =========================================

# -------------------------------
# 1. PATH & Environment
# -------------------------------

# Base PATH additions in ~/.profile
typeset -U path PATH

# Non-login terminals may start without the gem path from ~/.profile.
if [[ -z $RUBY_USER_BIN ]] && (( $+commands[ruby] )); then
    RUBY_USER_BIN=$(ruby -rrubygems -e 'print Gem.user_dir, "/bin"' 2>/dev/null) && export RUBY_USER_BIN
fi

path=(
    "$HOME/.local/bin"
    "$HOME/.local/scripts"
    "$HOME/.cargo/bin"
    "$HOME/.juliaup/bin"
    ${RUBY_USER_BIN:+"$RUBY_USER_BIN"}
    "$HOME/go/bin"
    "$HOME/.local/share/JetBrains/Toolbox/scripts"
    $path
)
# Arch's rustup package puts the rust-analyzer proxy outside /usr/bin.
if [[ -d /usr/lib/rustup/bin ]]; then
    path+=(/usr/lib/rustup/bin)
fi
export PATH

# mise setup
eval "$(mise activate zsh)"

# Language & Tools
# Preserve an explicit JDK; otherwise discover the runtime selected on PATH.
if (($+commands[java])) && [[ -z "${JAVA_HOME:-}" || ! -x "$JAVA_HOME/bin/java" ]]; then
    () {
        local java_home=${commands[java]:A:h:h}
        # Shims and wrappers may live outside the JDK.
        if [[ ! -r "$java_home/release" || ! -x "$java_home/bin/java" ]]; then
            java_home=$(command java -XshowSettings:properties -version 2>&1 |
                sed -n 's/^[[:space:]]*java.home = //p')
        fi
        # Java 8 reports its nested JRE rather than the enclosing JDK.
        if [[ "${java_home:t}" == jre && -x "$java_home/../bin/javac" ]]; then
            java_home="${java_home:h}"
        fi
        if [[ -n "$java_home" && -x "$java_home/bin/java" ]]; then
            export JAVA_HOME="$java_home"
        fi
    }
fi
typeset -T PKG_CONFIG_PATH pkg_config_path
typeset -U pkg_config_path
pkg_config_path=(/usr/local/lib/pkgconfig ${pkg_config_path:#})
export PKG_CONFIG_PATH

# Editor
export SUDO_EDITOR="nvim"
export EDITOR="nvim"
export VISUAL="nvim"

# Omarchy shell environment.
if (($+commands[omarchy-launch-browser])); then
    export BROWSER="${BROWSER:-omarchy-launch-browser}"
fi
export BAT_THEME=ansi
export MANROFFOPT="-c"
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

# FZF configuration
# Global defaults
export FZF_DEFAULT_OPTS="--height=60% --style=default"
# Ctrl-T: files & dirs
export FZF_CTRL_T_OPTS="--preview \
'if [[ -d {} ]]; then
   eza -T --level=1 --color=always {}
 elif [[ -f {} ]] && file --mime {} | grep -qv \"charset=binary\"; then
   bat --color=always --style=numbers --line-range=:500 {}
 else
   file {}
 fi'"
# Ctrl-R: history
export FZF_CTRL_R_OPTS="--preview 'echo {} | bat --language=sh --style=plain --color=always'"
# Alt-C: directories
export FZF_ALT_C_OPTS="--preview 'eza -T --level=1 --color=always {}'"

# Read the active Omarchy colors on every fzf invocation.
if [[ -r "$HOME/.config/fzf/theme.opts" ]]; then
    export FZF_DEFAULT_OPTS_FILE="$HOME/.config/fzf/theme.opts"
elif [[ -r ~/themes/fzf/catppuccin-fzf-mocha.sh ]]; then
    # Keep the existing theme on machines without this Omarchy integration.
    source ~/themes/fzf/catppuccin-fzf-mocha.sh
fi

# -------------------------------
# 2. Zinit (plugin manager)
# -------------------------------
if [[ ! -f $HOME/.local/share/zinit/zinit.git/zinit.zsh ]]; then
    print -P "%F{33} %F{220}Installing %F{33}ZDHARMA-CONTINUUM%F{220} Initiative Plugin Manager (%F{33}zdharma-continuum/zinit%F{220})…%f"
    command mkdir -p "$HOME/.local/share/zinit" && command chmod g-rwX "$HOME/.local/share/zinit"
    command git clone https://github.com/zdharma-continuum/zinit "$HOME/.local/share/zinit/zinit.git" &&
        print -P "%F{33} %F{34}Installation successful.%f%b" ||
        print -P "%F{160} The clone has failed.%f%b"
fi

source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"
autoload -Uz _zinit
((${+_comps})) && _comps[zinit]=_zinit

# Load a few important annexes, without Turbo
# (this is currently required for annexes)
zinit light-mode for \
    zdharma-continuum/zinit-annex-as-monitor \
    zdharma-continuum/zinit-annex-bin-gem-node \
    zdharma-continuum/zinit-annex-patch-dl \
    zdharma-continuum/zinit-annex-rust
### End of Zinit's installer chunk

# -------------------------------
# 3 zsh-vi-mode Config
# -------------------------------
# Increase recursion limit to prevent zle-hook warnings
typeset -g FUNCNEST=500

KEYTIMEOUT=1
ZVM_VI_SURROUND_BINDKEY=s-prefix
ZVM_SYSTEM_CLIPBOARD_ENABLED=true

# Keep preferred providers when available. Let vi-mode detect the rest.
if [[ -n $WSL_DISTRO_NAME || -n $WSL_INTEROP || $OSTYPE == (msys|cygwin|win32)* ]] &&
    (($+commands[win32yank.exe])); then
    ZVM_CLIPBOARD_COPY_CMD='win32yank.exe -i --crlf'
    ZVM_CLIPBOARD_PASTE_CMD='win32yank.exe -o --lf'
elif [[ -n $WAYLAND_DISPLAY ]] && (($+commands[wl-copy] && $+commands[wl-paste])); then
    ZVM_CLIPBOARD_COPY_CMD='wl-copy'
    ZVM_CLIPBOARD_PASTE_CMD='wl-paste -n'
elif [[ -n $DISPLAY ]] && (($+commands[xclip])); then
    ZVM_CLIPBOARD_COPY_CMD='xclip -selection clipboard'
    ZVM_CLIPBOARD_PASTE_CMD='xclip -selection clipboard -o'
fi

#load plugin, VI MODE plugin here
zinit ice depth=1
zinit light jeffreytse/zsh-vi-mode

# -------------------------------
# 4. Completion & FZF-Tab
# -------------------------------
# Completion styling
# disable sort when completing `git checkout`
zstyle ':completion:*:git-checkout:*' sort false
#set descriptions format to enable group support
# NOTE: don't use escape sequences (like '%F{red}%d%f') here, fzf-tab will ignore them
zstyle ':completion:*:descriptions' format '[%d]'
#set list-colors to enable filename colorizing
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
#force zsh not to show completion menu, which allows fzf-tab to capture the unambiguous prefix
zstyle ':completion:*' menu no
# case insensitive
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.cache/zsh"
#preview directory's content with eza when completing cd
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
#custom fzf flags
# NOTE: fzf-tab does not follow FZF_DEFAULT_OPTS by default
zstyle ':fzf-tab:*' fzf-flags --bind=tab:accept
#To make fzf-tab follow FZF_DEFAULT_OPTS.
# NOTE: This may lead to unexpected behavior since some flags break this plugin. See Aloxaf/fzf-tab#455.
zstyle ':fzf-tab:*' use-fzf-default-opts yes
#switch group using `<` and `>`
zstyle ':fzf-tab:*' switch-group '<' '>'
# tmux pupup
# zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup
# Refresh Zinit-managed completion links whenever the plugin updates
zinit ice blockf atpull'zinit creinstall -q .'
zinit light zsh-users/zsh-completions

# Local generated completions
fpath+=~/.zfunc

autoload -Uz compinit
compinit -C

# Register the generated Codex completion independently of .zcompdump so it
# works on both fresh and existing systems without forcing a cache rebuild.
if [[ -r "$HOME/.zfunc/_codex" ]]; then
    autoload -Uz _codex
    compdef _codex codex
fi

# Register the bootstrap-generated Juliaup completion.
if [[ -r "$HOME/.zfunc/_juliaup" ]]; then
    autoload -Uz _juliaup
    compdef _juliaup juliaup
fi

zinit cdreplay -q # recomended for performance?

# Let fzf-tab capture fzf's Tab widget before vi-mode initializes.
source <(fzf --zsh)

# Plugins
# Load fzf-tab immediately after compinit
zinit light Aloxaf/fzf-tab

# autosuggestions (Turbo, correct first-prompt behavior)
ZSH_AUTOSUGGEST_MANUAL_REBIND=true
zinit ice wait'1' lucid atload='_zsh_autosuggest_start'
zinit light zsh-users/zsh-autosuggestions

# Run after zsh-vi-mode has finished initializing
function zvm_after_init() {
    # 1) Re-run fzf keybindings so vi-mode can't break them
    source <(fzf --zsh)

    # 2) Make <Tab> use fzf-tab again in insert mode
    if (($+widgets[fzf-tab-complete])); then
        bindkey -M viins '^I' fzf-tab-complete
    fi

    # 3) Re-bind autosuggestions widgets once after vi-mode + our keybinds
    if (($+functions[_zsh_autosuggest_bind_widgets])); then
        _zsh_autosuggest_bind_widgets
    fi

    # 4) Your tmux sessionizer bindings (insert mode)
    bindkey -s '\ef' 'tmux-sessionizer\n'
    bindkey -M vicmd -s '\ef' 'i tmux-sessionizer\n'
    # long running sessions
    # bindkey -s '\el' 'tmux-sessionizer -s 0\n'
    # bindkey -s '\eo' 'tmux-sessionizer -s 1\n'
    # bindkey -s '\ep' 'tmux-sessionizer -s 2\n'
    # bindkey -s '\er' 'tmux-sessionizer -s 3\n'

    # normal mode bindings
    bindkey -M vicmd -s '\el' 'i tmux-sessionizer -s 0\n'
    bindkey -M vicmd -s '\eo' 'i tmux-sessionizer -s 1\n'
    bindkey -M vicmd -s '\ep' 'i tmux-sessionizer -s 2\n'
    bindkey -M vicmd -s '\er' 'i tmux-sessionizer -s 3\n'

    # 5) Queue history search with the lazy vi-mode bindings
    zvm_bindkey vicmd 'K' history-search-backward
    zvm_bindkey vicmd 'J' history-search-forward
}

# -------------------------------
# 5. History Configuration
# -------------------------------

HISTSIZE=32768
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_find_no_dups

# Ubuntu/Debian (Oh My Zsh command-not-found)
if [[ -f /etc/zsh_command_not_found ]]; then
    zinit snippet OMZP::command-not-found
fi

# Arch Linux (pkgfile)
if [[ -f /usr/share/doc/pkgfile/command-not-found.zsh ]]; then
    source /usr/share/doc/pkgfile/command-not-found.zsh
fi

# -------------------------------
# 6. Aliases
# -------------------------------

# Omarchy functions + aliases (safe)
[[ -f ~/.local/share/omarchy/default/bash/functions ]] &&
    source ~/.local/share/omarchy/default/bash/functions

# integrated into main aliases file
# [[ -f ~/.local/share/omarchy/default/bash/aliases ]] && \
#   source ~/.local/share/omarchy/default/bash/aliases

# overrides last
[[ -f ~/.config/aliases/aliases ]] &&
    source ~/.config/aliases/aliases

# yazi cd to directory
function y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")" || return

    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd <"$tmp"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp" >/dev/null 2>&1
}

# -------------------------------
# 7 Prompt
# -------------------------------

# export PYENV_ROOT="$HOME/.pyenv"
# [[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
# eval "$(pyenv init - zsh)"

eval "$(zoxide init zsh --cmd cd)"

# prevent funcnest
if [[ "${widgets[zle-keymap-select]#user:}" == "starship_zle-keymap-select" ||
    "${widgets[zle-keymap-select]#user:}" == "starship_zle-keymap-select-wrapped" ]]; then
    zle -N zle-keymap-select ""
fi
# Keep Omarchy's active palette in a generated config; honor explicit overrides.
if [[ -z "${STARSHIP_CONFIG:-}" ||
    "${STARSHIP_CONFIG:-}" == "$HOME/.local/state/starship/starship.toml" ]]; then
    unset STARSHIP_CONFIG
    if [[ -r "$HOME/.local/state/omarchy/current/theme.name" &&
        -r "$HOME/.config/omarchy/hooks/theme-set.d/starship.sh" ]] &&
        bash "$HOME/.config/omarchy/hooks/theme-set.d/starship.sh"; then
        export STARSHIP_CONFIG="$HOME/.local/state/starship/starship.toml"
    fi
fi
eval "$(starship init zsh)"

# Codex completion is generated into ~/.zfunc/_codex by the npm bootstrap.

# zsh-syntax-highlighting (Turbo, last)
zinit ice wait'1' lucid
zinit light zsh-users/zsh-syntax-highlighting

if [ -r "$HOME/.local/bin/env" ]; then
    . "$HOME/.local/bin/env"
fi

# Machine-specific overrides and completions.
if [[ -r "$HOME/.zshrc.local" ]]; then
    source "$HOME/.zshrc.local"
fi
