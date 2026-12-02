# Architecture

Ella is a Fedora KDE live ISO built with KIWI NG. The same image is both the
live desktop and the install source.

## Layout

- `Ella.kiwi` — image description: repositories, package lists, ISO/erofs settings.
- `config.sh` — runs in the build chroot; branding, services, icon theme.
- `root/` — files copied into the image (installer, scripts, systemd units, branding).
- `tools/` — build helpers and lint.
- `build.sh` — container/native/boxbuild driver; writes the ISO to `output/`.

## Install flow

The live session mounts the pristine root at `/run/rootfsbase`. `ella-install`
partitions the target (ESP or BIOS boot, a 1 GiB `/boot`, and a Btrfs root with
`@` and `@home`), optionally LUKS2-encrypts it, rsyncs `/run/rootfsbase` to it,
then configures locale, fstab/crypttab, the kernel/initramfs and GRUB. Nothing
from the live session is carried over.

## Snapshots

On first boot `ella-snapper-setup` creates a Snapper config for `/`; the
libdnf5 actions plugin snapshots around every `dnf` transaction. `grub-btrfsd`
mirrors those snapshots into a GRUB submenu so an earlier state can be booted.
