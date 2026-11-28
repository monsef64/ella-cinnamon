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

systemctl enable \
  plasmalogin.service \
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

for lnf in /usr/share/plasma/look-and-feel/*/contents/defaults; do
  [ -f "$lnf" ] || continue
  grep -q '^\[Wallpaper\]' "$lnf" || continue
  sed -i '/^\[Wallpaper\]/,/^\[/ s|^Image=.*|Image=Ella|' "$lnf"
  grep -q '^Image=Ella$' "$lnf" || printf '\n[Wallpaper]\nImage=Ella\n' >>"$lnf"
done

sq="'"
dq='"'
for js in /usr/share/plasma/look-and-feel/*/contents/plasmoidsetupscripts/org.kde.plasma.kick*.js; do
  [ -f "$js" ] || continue
  if grep -Eq "writeConfig\([${dq}${sq}]icon[${dq}${sq}]" "$js"; then
    sed -i --follow-symlinks -E "s/(writeConfig\([${dq}${sq}]icon[${dq}${sq}] *, *)[${dq}${sq}][^${dq}${sq}]*[${dq}${sq}]/\1\"ella\"/" "$js"
  else
    printf '\napplet.currentConfigGroup = ["General"];\napplet.writeConfig("icon", "ella");\n' >>"$js"
  fi
done

for d in /usr/share/plymouth/themes/spinner /usr/share/plymouth/themes/bgrt; do
  if [ -e "$d/watermark.png" ] || [ -L "$d/watermark.png" ] || [ "$d" = /usr/share/plymouth/themes/spinner ]; then
    mkdir -p "$d"
    rm -f "$d/watermark.png"
    install -m 0644 /usr/share/ella/plymouth-watermark.png "$d/watermark.png"
  fi
done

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
