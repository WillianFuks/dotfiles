typeset -U path
[[ ! -d $HOME/.local/bin ]] || path=("$HOME/.local/bin" "${path[@]}")
[[ ! -d $HOME/bin ]] || path=("$HOME/bin" "${path[@]}")
[[ ! -r $HOME/.cargo/env ]] || source "$HOME/.cargo/env"

export EDITOR=nvim VISUAL=nvim
if [[ -z ${LANG:-} ]]; then
    if [[ $OSTYPE == linux* ]]; then
        export LANG=C.UTF-8
    else
        export LANG=en_US.UTF-8
    fi
fi
[[ -o interactive ]] || return

HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_DUPS SHARE_HISTORY EXTENDED_HISTORY HIST_VERIFY HIST_REDUCE_BLANKS NO_BEEP

up-line-or-local-history() {
    zle set-local-history 1
    zle up-line-or-history
    zle set-local-history 0
}
down-line-or-local-history() {
    zle set-local-history 1
    zle down-line-or-history
    zle set-local-history 0
}
zle -N up-line-or-local-history
zle -N down-line-or-local-history

zmodload zsh/complist
autoload -Uz compinit
compinit
zstyle ':completion:*' menu select

# Source the first installed copy of a standalone plugin.
_zsh_load_plugin() {
    local plugin=$1 directory
    shift
    for directory in "$@"; do
        if [[ -r $directory/$plugin/$plugin.zsh ]]; then
            source "$directory/$plugin/$plugin.zsh"
            return 0
        fi
    done
    return 1
}
_zsh_plugin_dirs=("${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins")
[[ -z ${HOMEBREW_PREFIX:-} ]] || _zsh_plugin_dirs+=("$HOMEBREW_PREFIX/share")
case $OSTYPE in
    darwin*) _zsh_plugin_dirs+=(/opt/homebrew/share /usr/local/share) ;;
    linux*) _zsh_plugin_dirs+=(/usr/share /usr/local/share) ;;
esac

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
_zsh_load_plugin zsh-autosuggestions "${_zsh_plugin_dirs[@]}"

if [[ -o zle ]] && (( $+commands[fzf] )) && _zsh_fzf_init=$(fzf --zsh 2>/dev/null); then
    eval "$_zsh_fzf_init"
fi
unset _zsh_fzf_init

(( ! $+commands[zoxide] )) || eval "$(zoxide init zsh)"
(( ! $+commands[starship] )) || eval "$(starship init zsh)"
(( ! $+commands[direnv] )) || eval "$(direnv hook zsh)"

for _zsh_keymap in emacs viins; do
    bindkey -M "$_zsh_keymap" '^[OA' up-line-or-history
    bindkey -M "$_zsh_keymap" '^[OB' down-line-or-history
    bindkey -M "$_zsh_keymap" '^[[A' up-line-or-history
    bindkey -M "$_zsh_keymap" '^[[B' down-line-or-history
    bindkey -M "$_zsh_keymap" '^[[1;5A' up-line-or-local-history
    bindkey -M "$_zsh_keymap" '^[[1;5B' down-line-or-local-history
    bindkey -M "$_zsh_keymap" '^[b' backward-word
    bindkey -M "$_zsh_keymap" '^[f' forward-word
    if (( ${+widgets[autosuggest-accept]} )); then
        bindkey -M "$_zsh_keymap" '^E' autosuggest-accept
    fi
done
unset _zsh_keymap

# Keep Codex output in tmux scrollback for keyboard copy mode.
if [[ -n ${TMUX:-} ]]; then
    codex() {
        command codex --no-alt-screen "$@"
    }
fi

# Define host-specific aliases, SDK paths, and widgets here.
_zsh_local_config="${XDG_CONFIG_HOME:-$HOME/.config}/zsh/local.zsh"
[[ ! -r $_zsh_local_config ]] || source "$_zsh_local_config"
unset _zsh_local_config

# Load highlighting after all widgets have been defined.
_zsh_load_plugin zsh-syntax-highlighting "${_zsh_plugin_dirs[@]}"
unset _zsh_plugin_dirs
unfunction _zsh_load_plugin
