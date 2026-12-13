# tmux

Install tmux and the `tmux-256color` terminfo entry using the platform guide.
Check the entry with `infocmp tmux-256color`, then link the config with
`stow -v -t "$HOME" tmux`.

Use Ctrl+A as the prefix, Ctrl+H/L to cycle through windows, and prefix H/L
to reorder the current window without wrapping. Prefix `|` and `-` split in
the current pane's directory. Enter copies a selection and leaves copy mode
open. Clipboard forwarding uses the outer terminal's OSC 52 support.
