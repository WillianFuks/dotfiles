# Optional tuning for Ubuntu 24.04

Run commands from the repository root. Each section is independent. Stow only
manages Picom. Review system settings before copying them to another machine.

## Picom on i3 and X11

The [Picom config](../../../picom/.config/picom/picom.conf) uses GLX and
VSync with shadows and fades disabled. The i3 config starts Picom on login.
Preview the link first. If it conflicts, [back up the existing file](../../../README.md#existing-files-and-rollback).

```sh
stow -nv -t "$HOME" picom
stow -v -t "$HOME" picom
picom --config "$HOME/.config/picom/picom.conf" --diagnostics
```

Check for accelerated rendering. To revert, run `stow -D -t "$HOME" picom`,
restore your previous config and log in again.

## Compressed swap on an 8 GiB laptop

[zram-generator.conf](zram-generator.conf) creates a 4 GiB logical swap
device. LZ4 compresses pages on demand. Priority 100 puts it ahead of the
existing disk swap at priority -2. Leave disk swap enabled.

Check `swapon --show` and `zramctl` first. Skip these steps if another
service already manages ZRAM. The install command preserves existing files.

```sh
sudo apt install systemd-zram-generator
sudo cp -n platforms/linux/tuning/zram-generator.conf /etc/systemd/zram-generator.conf
sudo systemctl daemon-reload
sudo systemctl start dev-zram0.swap
swapon --show
zramctl
```

To undo a fresh installation, move the file you created out of
`/etc/systemd` and reboot. Avoid stopping active swap under memory pressure.

## Unused sharing services

Only on hosts that do not serve Samba shares or need automatic printer
queue creation, check the original states and disable the unused services.
Local printing via CUPS stays available.

```sh
systemctl is-enabled smbd nmbd cups-browsed
sudo systemctl disable --now smbd nmbd cups-browsed
systemctl is-active smbd nmbd cups-browsed cups
```

Skip missing units. To restore a previously enabled service, run
`sudo systemctl enable --now` followed by its unit name.

## Boot menu reference for the upgraded laptop

[98-ubuntu-kernel.cfg](98-ubuntu-kernel.cfg) records the local GRUB override
in `/etc/default/grub.d/`. Keep it out of automated installs. It assumes
Ubuntu's `linux-image-generic` metapackage, a standard GRUB menu and a
separate versioned kernel and initramfs. Other kernel tracks may differ.

After the release upgrade an older distribution's HWE kernel sorted ahead
of the working generic image. The override sets a four-second menu and uses
`GRUB_TOP_LEVEL` to put the generic image first, so selecting Ubuntu and
letting the timer expire choose the same entry. If the package lookup or
file checks fail, standard kernel ordering applies.

Before changing GRUB, back up the existing override and menu and retain a
known working fallback. Check the generated menu with `grub-script-check`
and inspect the first Ubuntu entry's kernel and initrd paths before rebooting.
Use Advanced options for Ubuntu to select a fallback. Restore the previous
override and run `sudo update-grub` to undo the change.
