# Dotfiles

Stow packages for the shared shell and editor setup, with optional desktop
configs for macOS and Linux.

## Install

1. Install dependencies using the [macOS guide](platforms/macos/README.md) or
   [Ubuntu 24.04 guide](platforms/linux/README.md).
2. From this checkout, preview the shared packages you want to link.

   ```sh
   stow -nv -t "$HOME" zsh starship tmux nvim git
   ```

3. Move any conflicting files you want to replace to a backup directory,
   preserving their relative paths. Run the preview again, then drop `-n`.

   ```sh
   stow -v -t "$HOME" zsh starship tmux nvim git
   ```

4. Start a fresh login shell and configure your Git identity.

   ```sh
   git config --global user.name "Your Name"
   git config --global user.email "you@example.com"
   ```

You can link any package by itself, for example `stow -v -t "$HOME" starship`.
The same preview and install steps apply to `aerospace ghostty` on macOS,
`i3 i3status alacritty picom` on Linux, and `btop` on either. Desktop and terminal
configs are linked under the default `~/.config`.

### Existing files and rollback

For example, if `~/.zshrc` is a regular file and Stow reports a conflict:

```sh
backup=$(mktemp -d "$HOME/dotfiles-backup.XXXXXX")
mv "$HOME/.zshrc" "$backup/.zshrc"
stow -nv -t "$HOME" zsh
stow -v -t "$HOME" zsh
```

To undo that migration, run the following from the checkout. If you open a
new shell, use the saved backup directory's path in place of `$backup`.

```sh
stow -D -v -t "$HOME" zsh
mv "$backup/.zshrc" "$HOME/.zshrc"
```

Unstow packages from an older checkout before linking their replacements.
The current Zsh config lives in `zsh/`.

Put machine-specific Zsh settings in `~/.config/zsh/local.zsh`. Keep
credentials, Git identity, shell history, and generated state in your home
directory. If you choose to change your login shell, verify the new config in
`zsh -l` before running `chsh`.
