# Ella <img src="branding/logo.png" width="40" alt="Ella logo">

***Ella*** is a Fedora Cinnamon desktop with the Zen kernel, built with *KIWI NG*.

![images](branding/scr1.png)

![images](branding/scr2.png)

### Install
Boot the ISO to start a Cinnamon live desktop; Ella's installer opens in GNOME Terminal. It supports UEFI and legacy BIOS; boot the ISO in the firmware mode you want installed.

The installer only asks for a username and password. The disk (when only one is usable), computer name, language, keyboard, timezone and encryption get sensible defaults, shown on a review screen where you can change any of them before confirming. Disk encryption (LUKS2) is on by default and unlocks with your account password; you can turn it off or use a separate passphrase. The installer erases the selected disk and installs with Btrfs. Choose "Exit to live desktop" to close the installer without installing. Installation time depends on the computer and storage; the installer shows phase timings when it finishes. After installation, remove the media and press Enter to reboot.

### Build the ISO
```
sudo ./build.sh                 # in a privileged Fedora 45 container (Podman/Docker)
sudo ./build.sh --native        # directly on a Fedora 45 host
```

GitHub Actions builds the ISO on every push, pull request and manual run
(*Actions → build → Run workflow*); download it from the run's `ella-iso` artifact.

Every build of `main` (each push, the weekly Monday build and manual runs) is also
published on the [Releases](../../releases) page with the ISO and `SHA256SUMS`, tagged
`build-YYYYMMDD.N` and marked *Latest*. For a named version, push a `v*` tag (for
example `git tag v0.3 && git push origin v0.3`); tags with a `-`, like `v0.3-rc1`,
are published as pre-releases. Builds of other branches and pull requests only
produce the artifact.

### Update & Maintain
`sudo dnf upgrade --refresh && sudo systemctl reboot`

### Installing apps
- Use GNOME Software (Flathub and Fedora packages) or `flatpak` for Flathub apps.
- `dnf install` for Fedora packages.

### Extra repositories
Ella keeps these COPR repositories enabled (in `/etc/yum.repos.d/`) so their packages
update with `dnf upgrade`:

| Repository | Provides |
| --- | --- |
| [`binarytree/linux-zen-fedora`](https://copr.fedorainfracloud.org/coprs/binarytree/linux-zen-fedora/) | `kernel-zen` (the Zen kernel, replacing Fedora's kernel) |
| [`sneexy/zen-browser`](https://copr.fedorainfracloud.org/coprs/sneexy/zen-browser/) | Zen Browser |
| [`faugus/faugus-launcher`](https://copr.fedorainfracloud.org/coprs/faugus/faugus-launcher/) | Faugus Launcher |
| [`infiniti151/flatpak-apps`](https://copr.fedorainfracloud.org/coprs/infiniti151/flatpak-apps/) | Amberol only (`includepkgs=amberol`, lowest priority) |

### Gaming
Faugus Launcher runs Windows games with UMU/Proton. Vulkan is installed for both
64-bit and 32-bit (`mesa-vulkan-drivers`, `vulkan-loader`), along with `vulkan-tools`
(`vulkaninfo`), GameMode, MangoHud and `steam-devices` (controller udev rules).
The Zen kernel is built with NTSYNC for Wine/Proton.

### Snapshots
On first boot Ella creates a [Snapper](http://snapper.io/) config for `/` and takes a Btrfs snapshot before and after every `dnf` transaction (the last 10 are kept). Your home is not snapshotted.
```
sudo snapper -c root list
sudo snapper -c root status 12..13      # what a transaction changed
sudo snapper -c root undochange 12..13  # undo those file changes
```
The snapshots also appear in an *Ella snapshots* submenu in the GRUB boot menu (via grub-btrfs). To roll back, boot the snapshot you want, then make it the default and reboot:
```
sudo snapper -c root rollback 12
sudo systemctl reboot
```
`undochange` reverts individual files without rebooting.

### Multimedia codecs
Open *Install Multimedia Codecs* from the app menu (or run `ella-codecs`). It enables RPM Fusion and swaps `ffmpeg-free` for full `ffmpeg`.

### NVIDIA
Not set up by default. After `ella-codecs`: `sudo dnf install akmod-nvidia`, wait for the module to build, then reboot. With Secure Boot on, enroll a key first (`kmodgenca` + `mokutil --import`) or the module won't load.

### Disk encryption
Optional, chosen in the installer (default: on). When enabled, you enter a LUKS2 passphrase at boot. TPM2 auto-unlock is not set up by default. Choosing no encryption skips the passphrase prompt but leaves data readable by anyone with the disk.

### Apps Pre-installed 

- Cinnamon desktop (X11) with LightDM and Slick Greeter
- Zen kernel (`kernel-zen`)
- Zen Browser
- Nautilus (file manager)
- GNOME Terminal
- Xed (text editor)
- File Roller (archive manager)
- Loupe (image viewer)
- Amberol (music player)
- Celluloid (media player)
- GNOME System Monitor
- Faugus Launcher (games)
- GParted and smartmontools
- Gnote
- GNOME Software
- neovim
- btop
- fastfetch

### Dev tools Pre-installed
 - gcc
- gcc-c++
- clang 
- clang-tools-extra
- cmake
-  ninja-build
- make 
- gdb 
- lldb 
- valgrind 
- git
- curl
- pkgconf-pkg-config
- openssl-devel 
- python3
- python3-pip 
- python3-devel 

### License
[MIT](LICENSE)
