# Zsh

Install the standalone autosuggestions and syntax-highlighting plugins from
your platform guide. Link the shell and prompt with `stow zsh starship`.
Existing framework or prompt installations can stay on disk while you test the
new setup and retain your previous startup files for rollback.

Regular Up/Down uses shared history. Ctrl+Up/Down uses the current shell's
history. Ctrl+E accepts an autosuggestion and Alt+B/F moves by words. For a
terminal that maps Alt to a different action, enable Meta escape sequences
for the Alt key you use in the shell.

Add host-specific aliases and SDK paths to `~/.config/zsh/local.zsh`. The
repo ignores that file if Stow linked the whole Zsh config directory.
