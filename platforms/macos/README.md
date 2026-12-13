# macOS setup

Install [Homebrew](https://brew.sh/) and run this from the dotfiles checkout.

```sh
brew bundle --file=platforms/macos/Brewfile
```

Use macOS's built-in Zsh or the Homebrew Zsh, then start a new login shell. The
tracked `.zprofile` initializes Homebrew and loads OrbStack's shell integration
when installed.

For the desktop tools, install the optional bundle and link the packages you
want. The commands are independent of the shared configuration.

```sh
brew bundle --file=platforms/macos/Brewfile.desktop
stow -nv -t "$HOME" aerospace ghostty
stow -v -t "$HOME" aerospace ghostty
```

AeroSpace uses Command bindings. The current Mac maps its physical Alt key to
Command in macOS modifier settings, so that physical key matches the remapped
i3 modifier. Apply the same mapping for the same muscle memory. Ghostty's
`macos-option-as-alt` setting controls which Option key sends Meta sequences
to the shell.

Install OrbStack separately if you use the Docker-backed Neovim Go language
server. Verify `docker info` works in a shell before opening a Go project. For
the optional monitor config, install `btop` with Homebrew and stow its package.

The macOS smoke tests used Zsh 5.9, tmux 3.6b, Neovim 0.12.2, fzf 0.73.1,
and Starship 1.25.1.
