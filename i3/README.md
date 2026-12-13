# i3

See the [Ubuntu desktop setup](../platforms/linux/README.md#i3-desktop).
The config launches Alacritty and uses an XKB Alt/Super swap so its Mod4
bindings follow the physical Alt key. On a keyboard where you want to use
physical Super instead, remove the `setxkbmap` startup binding in your config.

The status bar discovers an Ethernet interface automatically. Battery and
brightness controls still depend on the hardware and drivers.
