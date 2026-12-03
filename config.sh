#!/bin/bash

set -euxo pipefail

test -f /.kconfig && . /.kconfig
test -f /.profile && . /.profile

: "${kiwi_iname:=Ella}"
echo "Configure image: [$kiwi_iname]..."

/usr/libexec/ella-branding

echo 'nameserver 1.1.1.1' >/etc/resolv.conf
# Flathub remote.
mkdir -p /etc/flatpak/remotes.d
curl -fsSL https://dl.flathub.org/repo/flathub.flatpakrepo -o /etc/flatpak/remotes.d/flathub.flatpakrepo

# Zen kernel only: drop any stock Fedora kernel that slipped in, and make sure every
# kernel-zen has its modules indexed and a /boot/vmlinuz-<kver> for KIWI's dracut step.
mapfile -t stock_kernels < <(rpm -qa --qf '%{NAME}\n' 'kernel*' |
  grep -Ex 'kernel(-core|-modules|-modules-core|-modules-extra|-devel|-devel-matched)?' || true)
if [ "${#stock_kernels[@]}" -gt 0 ]; then
  rpm -e --nodeps "${stock_kernels[@]}"
fi
for moddir in /usr/lib/modules/*; do
  kv=${moddir##*/}
  [ -f "$moddir/vmlinuz" ] || continue
  depmod -a "$kv"
  [ -f "/boot/vmlinuz-$kv" ] || install -m 0755 "$moddir/vmlinuz" "/boot/vmlinuz-$kv"
done
printf 'UPDATEDEFAULT=yes\nDEFAULTKERNEL=kernel-zen-core\n' >/etc/sysconfig/kernel

systemctl enable \
  lightdm.service \
  NetworkManager \
  bluetooth \
  power-profiles-daemon \
  firewalld \
  cups.socket \
  fstrim.timer \
  snapper-cleanup.timer \
  ella-snapper-setup.service \
  ella-btrfs-scrub.timer \
  ella-branding.service \
  ella-branding.path

# Only one display manager.
for dm in gdm sddm plasmalogin lxdm; do
  systemctl disable "$dm.service" 2>/dev/null || true
done
ln -sf /usr/lib/systemd/system/lightdm.service /etc/systemd/system/display-manager.service

for d in /usr/share/plymouth/themes/spinner /usr/share/plymouth/themes/bgrt; do
  if [ -e "$d/watermark.png" ] || [ -L "$d/watermark.png" ] || [ "$d" = /usr/share/plymouth/themes/spinner ]; then
    mkdir -p "$d"
    rm -f "$d/watermark.png"
    install -m 0644 /usr/share/ella/plymouth-watermark.png "$d/watermark.png"
  fi
done

# Fluent icon theme (vinceliuice/Fluent-icon-theme, GPL-3.0), pinned; default icon theme
# for Cinnamon, GTK apps and the login screen (see 90_ella-cinnamon.gschema.override).
fluent_rev=c8a244f571ef8fb47812bdc9dbce76546cedce69
fluent_tmp=$(mktemp -d)
curl -fsSL "https://codeload.github.com/vinceliuice/Fluent-icon-theme/tar.gz/${fluent_rev}" |
  tar -xz -C "$fluent_tmp" --strip-components=1
(cd "$fluent_tmp" && ./install.sh -d /usr/share/icons)
rm -rf "$fluent_tmp"
for theme in /usr/share/icons/Fluent*/; do
  gtk-update-icon-cache -f -q "$theme" || true
done

# Cinnamon/GTK defaults (theme, wallpaper, icons, dark mode, terminal, menu favourites).
glib-compile-schemas /usr/share/glib-2.0/schemas

# Panel applet defaults: Ella logo on the menu button, Ella's apps pinned to the panel.
python3 - <<'PYEOF'
import json

applets = "/usr/share/cinnamon/applets"
changes = {
    "menu@cinnamon.org": {
        "menu-custom": True,
        "menu-icon": "/usr/share/pixmaps/ella.png",
        "menu-label": "",
    },
    "grouped-window-list@cinnamon.org": {
        "pinned-apps": [
            "zen-browser.desktop",
            "org.gnome.Nautilus.desktop",
            "org.gnome.Terminal.desktop",
            "faugus-launcher.desktop",
        ],
    },
}
for applet, keys in changes.items():
    path = f"{applets}/{applet}/settings-schema.json"
    try:
        with open(path, encoding="utf-8") as f:
            schema = json.load(f)
    except FileNotFoundError:
        print(f"warning: {path} not found; keeping upstream defaults")
        continue
    for key, value in keys.items():
        if key in schema:
            schema[key]["default"] = value
        else:
            print(f"warning: {applet} has no '{key}' setting")
    with open(path, "w", encoding="utf-8") as f:
        json.dump(schema, f, indent=4, ensure_ascii=False)
        f.write("\n")
PYEOF

# Nautilus is the file manager; Nemo stays only because Cinnamon draws the desktop with it.
if [ -f /usr/share/applications/nemo.desktop ]; then
  sed -i "/^NoDisplay=/d; /^\[Desktop Entry\]/a NoDisplay=true" /usr/share/applications/nemo.desktop
fi

# Bootable snapshots: grub-btrfs adds a snapshots submenu to GRUB (GPL-3.0), pinned.
grub_btrfs_rev=38cd2fa419e4c1c0f1e345a374b37c040c170047
grub_btrfs_tmp=$(mktemp -d)
curl -fsSL "https://codeload.github.com/Antynea/grub-btrfs/tar.gz/${grub_btrfs_rev}" |
  tar -xz -C "$grub_btrfs_tmp" --strip-components=1
make -C "$grub_btrfs_tmp" install GRUB_UPDATE_EXCLUDE=true
rm -rf "$grub_btrfs_tmp"
# Point grub-btrfs at Fedora's GRUB names/locations and allow encrypted roots.
sed -i \
  -e 's|^#\?GRUB_BTRFS_MKCONFIG=.*|GRUB_BTRFS_MKCONFIG=/usr/bin/grub2-mkconfig|' \
  -e 's|^#\?GRUB_BTRFS_GRUB_DIRNAME=.*|GRUB_BTRFS_GRUB_DIRNAME="/boot/grub2"|' \
  -e 's|^#\?GRUB_BTRFS_SCRIPT_CHECK=.*|GRUB_BTRFS_SCRIPT_CHECK=grub2-script-check|' \
  -e 's|^#\?GRUB_BTRFS_ENABLE_CRYPTODISK=.*|GRUB_BTRFS_ENABLE_CRYPTODISK="true"|' \
  /etc/default/grub-btrfs/config
systemctl enable grub-btrfsd.service

# Keep the installed system graphical.
systemctl set-default graphical.target

rm -f /etc/machine-id
echo 'uninitialized' >/etc/machine-id
rm -f /var/lib/systemd/random-seed

echo "GRUB_DEFAULT=saved" >>/etc/default/grub
echo "GRUB_DISABLE_SUBMENU=true" >>/etc/default/grub
echo "GRUB_DISABLE_RECOVERY=true" >>/etc/default/grub

passwd -d root
passwd -l root

touch /var/lib/rpm/.updated
touch /var/lib/rpm/.rpmdb

# Anaconda stays installed (the live boot needs it) but never shows a launcher.
for f in /usr/share/applications/liveinst.desktop /usr/share/applications/org.fedoraproject.AnacondaInstaller.desktop; do
  if [ -f "$f" ]; then
    sed -i "/^NoDisplay=/d; /^\[Desktop Entry\]/a NoDisplay=true" "$f"
  fi
done

chmod 0755 /usr/bin/ella-install /usr/bin/ella-codecs
echo "Ella image configuration complete"
