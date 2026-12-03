# Architecture

Ella is a Fedora Cinnamon live ISO with the Zen kernel, built with KIWI NG. The same image is both the
live desktop and the install source.

## Layout

- `Ella.kiwi` — image description: repositories, package lists, ISO/erofs settings.
- `config.sh` — runs in the build chroot; Zen kernel setup, services, icon theme,
  GSettings schemas and Cinnamon panel applet defaults.
- `root/` — files copied into the image (installer, scripts, systemd units, branding).
- `tools/` — build helpers and lint.
- `build.sh` — container/native/boxbuild driver; writes the ISO to `output/`.

## Desktop

- Cinnamon on X11, started by LightDM with Slick Greeter
  (`root/etc/lightdm/lightdm.conf.d/50-ella.conf`, `root/etc/lightdm/slick-greeter.conf`).
- Defaults (Mint-Y-Dark, Fluent-dark icons, dark color scheme, wallpaper, GNOME
  Terminal as the terminal, menu favourites) live in
  `root/usr/share/glib-2.0/schemas/90_ella-cinnamon.gschema.override`; users can
  change all of them. Default apps are in `root/etc/xdg/mimeapps.list` and
  `root/etc/xdg/cinnamon-mimeapps.list`.
- The live session's autologin is written by `/var/lib/livesys/livesys-session-extra`
  at live boot only, so it never reaches an installed system.

## Kernel and extra repositories

The Zen kernel (`kernel-zen`) comes from COPR `binarytree/linux-zen-fedora`;
Fedora's `kernel*` packages are excluded in `Ella.kiwi` and `config.sh` sets
`DEFAULTKERNEL=kernel-zen-core`. Zen Browser, Faugus Launcher and Amberol also come
from COPR. The repositories are listed in `Ella.kiwi` for the build and in
`root/etc/yum.repos.d/` for the installed system.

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
