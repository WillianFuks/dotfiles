# Ubuntu 24.04 LTS setup

Enable Ubuntu's Universe repository if needed. Install the shared shell and
editor dependencies with APT.

```sh
sudo apt update
sudo apt install git zsh stow tmux ncurses-bin ncurses-term \
  zsh-autosuggestions zsh-syntax-highlighting zoxide direnv \
  ripgrep fd-find eza bat gh jq curl ca-certificates \
  build-essential pkg-config unzip xz-utils python3 python3-venv
mkdir -p "$HOME/.local/bin"
```

Ubuntu names two of these executables `fdfind` and `batcat`. To use the same
commands as on the Mac, create these links if `fd` or `bat` is missing. The
commands leave existing destinations in place.

```sh
command -v fd >/dev/null || ln -s /usr/bin/fdfind "$HOME/.local/bin/fd"
command -v bat >/dev/null || ln -s /usr/bin/batcat "$HOME/.local/bin/bat"
```

## Upstream tools

Ubuntu 24.04's fzf package predates the `fzf --zsh` integration. Install a
current release from [fzf](https://github.com/junegunn/fzf/releases) and extract
the `fzf` binary to `~/.local/bin`. Use the `linux_amd64` archive for
`x86_64`, or `linux_arm64` for `aarch64`. Verify the download against the
release's checksum list.

Install [Starship](https://starship.rs/guide/) using the upstream Linux
instructions or its release archives. For a manual install, use the
`x86_64-unknown-linux-musl` or `aarch64-unknown-linux-musl` archive and its
matching checksum, then place the `starship` binary in `~/.local/bin`.
The `.sha256` file contains only the digest. To verify the download, run
`printf '%s  %s\n' "$(cat "$archive.sha256")" "$archive" | sha256sum -c`
with `archive` set to the downloaded archive's filename.

From the dotfiles root, install Neovim and Lazygit using their upstream
releases. These scripts handle both CPU architectures and default to
`~/.local`. Set `INSTALL_PREFIX` to use another directory.

```sh
bash nvim/.config/nvim/bin/install_neovim.sh
bash nvim/.config/nvim/bin/install_lazygit.sh
```

Install [Node.js 24 LTS](https://nodejs.org/en/download) with npm for Neovim's
JavaScript tooling. Use the `linux-x64` or `linux-arm64` binary distribution,
or a version manager that exposes both commands in your login shell. Install
Tree-sitter CLI 0.26.1 or newer for Neovim's parser builds, for example with
`npm install -g --prefix "$HOME/.local" tree-sitter-cli`. For Python tooling,
[uv](https://docs.astral.sh/uv/getting-started/installation/)
is optional. Install Docker Engine separately for containerized Go LSP and
verify that `docker info` works from the same account running Neovim.

Follow the [Stow instructions](../../README.md#install) to activate the
shared config. Start a new login shell before checking installed commands.

The Ubuntu arm64 smoke tests used Zsh 5.9, tmux 3.4, Neovim 0.12.2,
Lazygit 0.62.1, fzf 0.73.1, Starship 1.25.1, and i3 4.23.

## i3 desktop

Run i3 in an Xorg session. Install the utilities invoked by the tracked
bindings, including X11 clipboard support for Neovim.

```sh
sudo apt install i3 i3status alacritty dex dmenu network-manager-gnome \
  blueman pasystray pavucontrol pipewire-pulse wireplumber libspa-0.2-bluetooth \
  pulseaudio-utils playerctl x11-xserver-utils x11-xkb-utils python3-xlib xclip \
  unclutter xbacklight picom redshift flameshot fonts-jetbrains-mono
stow -nv -t "$HOME" i3 i3status alacritty
stow -v -t "$HOME" i3 i3status alacritty
```

Select i3 at login. Super (Command on the Keychron) is the i3 modifier.
The config maps Caps Lock to Escape and leaves Alt and Super unchanged.
The keyboard-hotplug helper restores the Caps Lock mapping after reconnects.
See [optional laptop tuning](tuning/README.md)
for Picom, compressed swap, service choices and the boot menu.
If you want matching terminal typography, set JetBrains Mono in Alacritty.
For the optional resource monitor, install `btop` from APT and link its
package separately.

### Dell P2725QE input switching

In i3, **Ctrl+Shift+M** switches the Dell from Ubuntu on HDMI to the Mac
on USB-C. Enable DDC/CI in the monitor menu and install the optional tools.

```sh
sudo apt install ddcutil libnotify-bin acl
sudo modprobe i2c-dev
sudo ddcutil detect
```

Check the Dell's bus number in the output. If your user lacks access, grant
access to that device only (replace 2 with the detected number).

```sh
sudo setfacl -m "u:$USER:rw" /dev/i2c-2
ddcutil --bus 2 getvcp 60
```

The ACL expires when the device is recreated, including at reboot. To grant
the active local desktop user persistent access to this HDMI adapter, run
`sh platforms/linux/setup-monitor-access.sh` from the repo root. It installs
a udev rule that matches the unique adapter name and applies it immediately.

The [switch script](../../i3/.config/i3/monitor-usbc) and setup script require
exactly one `card*-HDMI-A-1/ddc` match so GPU numbering can change across boots.
The shortcut selects USB-C (`0x1b`). Check the connector and input
code before using it on other hardware. HDMI-1 on this Dell is `0x11`.
