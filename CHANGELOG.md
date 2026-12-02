# Changelog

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
