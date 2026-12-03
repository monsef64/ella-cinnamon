# Changelog

## Unreleased
- CI: every build of `main` (push, weekly schedule, manual run) is published as its own GitHub Release (`build-YYYYMMDD.N`, marked Latest) with the ISO and checksums; builds of `main` are no longer cancelled midway.
- Desktop: KDE Plasma replaced by Cinnamon (X11) with LightDM + Slick Greeter, Mint-Y-Dark theme, Fluent-dark icons and a dark color scheme.
- Apps: GTK apps replace the KDE ones: Nautilus, GNOME Terminal (replacing Kitty, also used by the installer), Xed, File Roller, Loupe, Amberol, GNOME System Monitor and GNOME Software.
- Kernel: the Zen kernel (`kernel-zen`, COPR `binarytree/linux-zen-fedora`) replaces Fedora's kernel.
- Browser: Zen Browser (COPR `sneexy/zen-browser`) replaces Firefox.
- Gaming: Faugus Launcher, 64- and 32-bit Vulkan, `vulkan-tools`, GameMode, MangoHud and `steam-devices`.
- COPR repositories stay enabled on installed systems; the Amberol COPR is limited to `amberol` with the lowest priority.
- CI: frees runner disk space, uploads the ISO artifact for every push, pull request and manual run, and publishes a GitHub Release (no longer a draft) for `v*` tags.
- Snapshots are now bootable: a "Ella snapshots" submenu is added to GRUB (grub-btrfs), so an earlier state can be booted directly.
- Added `CONTRIBUTING.md`, `SECURITY.md` and `docs/architecture.md`.
- Installer: simpler flow. Only username and password are asked; one review screen shows disk, language, keyboard, timezone and encryption with a "Change settings" option.
- Installer: a single usable disk is selected automatically; the erase confirmation still names the disk and defaults to "no".
- Installer: encryption defaults to on, unlocked with the account password (a separate passphrase or no encryption is one menu choice away).
- Installer: usernames are lowercased for you; Esc or Ctrl-C backs out quietly instead of reporting a failure.
- Installer: timezone is guessed from Fedora's geo-IP service (falls back to the live session's timezone when offline).

## 0.2
- Fluent icon theme (Fluent-dark) is now the default Plasma icon theme.
- Restored Display & Monitor settings (`kscreen`, `systemsettings` added to the image).
- Installer: total and per-step times are shown in minutes and seconds.
- Installer: passwords can be any length (only empty is rejected).

## 0.1 
- KIWI NG live ISO with minimal KDE Plasma and a Kitty terminal installer: UEFI and legacy BIOS, Btrfs with optional LUKS2 encryption, language/keyboard/timezone prompts.
- KDE Discover with RPM and Flatpak support; opt-in multimedia codecs (`ella-codecs`).
- Snapper snapshots around every `dnf` transaction; monthly Btrfs scrub; weekly `fstrim`.
- Themed login screen; `os-release` with Ella name, URLs and image version.
- CI builds the ISO; tagged releases ship checksums.
