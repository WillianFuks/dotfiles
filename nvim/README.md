# Neovim

Follow the [macOS](../platforms/macos/README.md) or
[Ubuntu](../platforms/linux/README.md) guide to install Neovim, Lazygit, and the
editor prerequisites. Link the config with `stow -v -t "$HOME" nvim` from the
repo root. Start Neovim and allow Lazy and Mason to finish installing plugins
and language tools. Run `:checkhealth` to review providers and dependencies.

The Go language server uses Docker. Use a running Docker engine with access
to your project directory before opening a Go project.
