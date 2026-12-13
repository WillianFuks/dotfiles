# Prefer the active Homebrew installation and support both Mac architectures.
if (( ! $+commands[brew] )); then
    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv zsh)"
    elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv zsh)"
    fi
else
    eval "$(brew shellenv zsh)"
fi

# The versioned Homebrew Node formula is keg-only.
if (( ! $+commands[node] )) && [[ -n ${HOMEBREW_PREFIX:-} && -d $HOMEBREW_PREFIX/opt/node@24/bin ]]; then
    path+=("$HOMEBREW_PREFIX/opt/node@24/bin")
fi

[[ ! -r $HOME/.orbstack/shell/init.zsh ]] || source "$HOME/.orbstack/shell/init.zsh"
