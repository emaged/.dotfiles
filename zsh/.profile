# -------------------------------
# 1. PATH & Environment
# -------------------------------
# Base PATH additions
if command -v ruby >/dev/null 2>&1 &&
    RUBY_USER_BIN=$(ruby -rrubygems -e 'print Gem.user_dir, "/bin"' 2>/dev/null) &&
    [ -n "$RUBY_USER_BIN" ]; then
    export RUBY_USER_BIN
    export PATH="$RUBY_USER_BIN:$PATH"
fi
export PATH="$PATH:$HOME/go/bin"
export PATH="$HOME/.local/scripts:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"

# >>> juliaup initialize >>>

# !! Contents within this block are managed by juliaup !!

case ":$PATH:" in
    *:"$HOME/.juliaup/bin":*)
        ;;

    *)
        export PATH="$HOME/.juliaup/bin${PATH:+:${PATH}}"
        ;;
esac

# <<< juliaup initialize <<<


# Added by Toolbox App
export PATH="$PATH:$HOME/.local/share/JetBrains/Toolbox/scripts"

if [ -r "$HOME/.local/bin/env" ]; then
    . "$HOME/.local/bin/env"
fi
