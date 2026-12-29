#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
V=$(cat /etc/jubatus-variant); G=$(cat /etc/jubatus-greeter)
apt-get update
# Jubatus .deb'leri: bağımlılıklar (Qt 6.8, lxpolkit, xwayland...) ve önerilenler apt ile çözülür; hata olursa build DURUR
apt-get install -y zstd
mkdir -p /etc/xdg/menus/applications-merged /usr/share/desktop-directories /usr/share/applications
# Önerilenler kapalı (build-essential, plocate, aria2 gibi ağır paketler girmesin); Nisora'nın gerçekten gereken önerileri elle:
EXTRA="bluez fonts-inter fonts-jetbrains-mono fonts-noto-color-emoji gir1.2-gtk-3.0 gir1.2-vte-2.91 papirus-icon-theme pipewire-pulse playerctl power-profiles-daemon python3-gi rfkill upower wlr-randr xdg-desktop-portal-gtk"
if ! apt-get install -y --no-install-recommends /opt/jubatus/pool/*.deb $EXTRA; then
  # chroot'ta masaüstü menü komutları çalışmaz: geçici boş komutlarla kurulumu bitir
  for c in xdg-desktop-menu xdg-icon-resource xdg-desktop-icon; do printf '#!/bin/sh\nexit 0\n' > /usr/local/bin/$c; chmod +x /usr/local/bin/$c; done
  dpkg --configure -a
  apt-get install -y --no-install-recommends -f
  rm -f /usr/local/bin/xdg-desktop-menu /usr/local/bin/xdg-icon-resource /usr/local/bin/xdg-desktop-icon
fi
dpkg --audit | grep . && { echo "HATA: bozuk paket kaldi"; exit 1; } || true
[ $V != gui ] && rm -rf /opt/jubatus/pool
systemctl enable NetworkManager apparmor ufw jubatus-apt-lists.timer
systemctl mask man-db.timer || true
sed -i "s/^UMASK.*/UMASK\t\t027/" /etc/login.defs
ufw default deny incoming; sed -i 's/ENABLED=no/ENABLED=yes/' /etc/ufw/ufw.conf
printf 'APT::Periodic::Update-Package-Lists "1";\nAPT::Periodic::Unattended-Upgrade "1";\n' > /etc/apt/apt.conf.d/20auto-upgrades
chk() {
 if [ $V = gui ]; then
  L=$(dpkg -L nisora nisora-sddm-theme 2>/dev/null | grep -E '/(wayland-)?sessions/.*\.desktop$' || true)
  echo "Oturum adaylari:"; echo "$L"
  S=""; for f in $L; do grep -qi '^Name=.*nisora' "$f" && { S=$f; break; }; done
  [ -n "$S" ] || S=$(echo "$L" | grep '^/usr/share/' | grep -vi wayfire | head -1)
  [ -n "$S" ] || { echo "HATA: Nisora oturum dosyasi bulunamadi (yalnizca Wayfire var olabilir). Yukaridaki adaylari gonder."; exit 1; }
  case "$S" in
   /usr/share/wayland-sessions/*|/usr/share/xsessions/*) N=$(basename "$S") ;;
   *) mkdir -p /usr/share/wayland-sessions; ln -sf "$S" /usr/share/wayland-sessions/nisora.desktop; N=nisora.desktop ;;
  esac
  echo $N > /etc/jubatus-session
  E=$(sed -n 's/^Exec=//p' "$S" | head -1 | cut -d' ' -f1)
  echo "Nisora oturumu: $S  (Exec: $E)"
  command -v "$E" >/dev/null 2>&1 || [ -x "$E" ] || echo "UYARI: oturum komutu PATH'te bulunamadi: $E"
 fi
 echo "--- jubatus.plymouth:"; cat /usr/share/plymouth/themes/jubatus/jubatus.plymouth; ls /usr/share/plymouth/themes/jubatus | head -6
 for k in ImageDir ScriptFile; do p=$(sed -n "s/^$k=//p" /usr/share/plymouth/themes/jubatus/jubatus.plymouth | head -1); [ -z "$p" ] || [ -e "$p" ] || echo "UYARI: Plymouth $k yolu yok: $p"; done
 for i in /boot/initrd.img-*; do
  lsinitramfs "$i" > /tmp/initrd.lst
  for f in themes/jubatus/jubatus.script themes/jubatus/logo.png plymouth/script.so plymouth/renderers/drm.so; do grep -q "$f" /tmp/initrd.lst || { echo "HATA: initramfs icinde yok: $f"; exit 1; }; done
 done
 [ $V = gui ] && { python3 -c "import PyQt6.QtQml, PyQt6.QtQuick, PyQt6.QtWidgets, PyQt6.QtSvg" || { echo "HATA: PyQt6 QML modulleri eksik"; exit 1; }; python3 -c "import gi; gi.require_version('Gtk','3.0'); gi.require_version('WebKit2','4.1'); from gi.repository import Gtk, WebKit2" || { echo "HATA: jubatus-security icin WebKit eksik"; exit 1; }; command -v lynis >/dev/null || { echo "HATA: lynis yok"; exit 1; }; }
 [ $V = gui ] && { python3 -c "import tkinter, PIL.ImageTk, psutil" || { echo "HATA: x-settings/x-shot icin Python Tk bilesenleri eksik"; exit 1; }; command -v Xwayland >/dev/null || { echo "HATA: Xwayland yok"; exit 1; }; [ -x /opt/nisora/venv/bin/python ] || echo "UYARI: /opt/nisora/venv olusmamis"; [ -f /usr/share/sddm/themes/breeze/theme.conf.user ] || { echo "HATA: SDDM breeze temasi hazir degil"; exit 1; }; for c in brightnessctl gnome-system-monitor notify-send; do command -v $c >/dev/null || { echo "HATA: $c yok"; exit 1; }; done; [ -f /usr/share/color-schemes/BreezeDark.colors ] || echo "UYARI: Breeze renk semasi yok (KDE koyu tema calismaz)"; }
 LP=$(ls -d /opt/*/lib /opt/*/lib/x86_64-linux-gnu 2>/dev/null | tr '\n' ':' || true); for f in /opt/*/bin/* /opt/*/lib/*/bin/* /usr/bin/gnome-system-monitor; do [ -f "$f" ] && [ -x "$f" ] && LD_LIBRARY_PATH=$LP ldd "$f" 2>/dev/null | grep -q 'not found' && { echo "UYARI: eksik kutuphane: $f"; LD_LIBRARY_PATH=$LP ldd "$f" | grep 'not found'; }; done
 ls /boot/vmlinuz-* >/dev/null || { echo "HATA: kernel yok"; exit 1; }
}
[ $V = rootfs ] && exit 0
P=/usr/share/plymouth/themes/jubatus; mkdir -p $P; cp -r /usr/share/jubatus/plymouth/. $P/
update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth $P/jubatus.plymouth 200
update-alternatives --set default.plymouth $P/jubatus.plymouth
mkdir -p /etc/plymouth; printf '[Daemon]\nTheme=jubatus\nShowDelay=0\nDeviceTimeout=8\nUseSimpledrm=1\n' > /etc/plymouth/plymouthd.conf
plymouth-set-default-theme jubatus
mkdir -p /etc/default/grub.d
printf 'GRUB_CMDLINE_LINUX_DEFAULT="quiet splash loglevel=3 plymouth.ignore-serial-consoles"\nGRUB_DISTRIBUTOR="Jubatus OS"\nGRUB_GFXMODE=auto\nGRUB_GFXPAYLOAD_LINUX=keep\nGRUB_DISABLE_OS_PROBER=false\n' > /etc/default/grub.d/jubatus.cfg
systemctl enable jubatus-checkdisc.service
if [ $V = tui ]; then echo 'GRUB_TERMINAL_OUTPUT=console' >> /etc/default/grub.d/jubatus.cfg; printf '#!/bin/sh\ncat <<EOF\nset menu_color_normal=light-green/black\nset menu_color_highlight=black/light-green\nset color_normal=light-green/black\nset color_highlight=black/light-green\nEOF\n' > /etc/grub.d/05_jubatus_tui; chmod 755 /etc/grub.d/05_jubatus_tui; update-initramfs -u; chk; exit 0; fi
mkdir -p /var/lib/jubatus; touch /var/lib/jubatus/harden-pending
install -d /etc/apt/keyrings
wget -q -O /etc/apt/keyrings/mozilla.asc https://packages.mozilla.org/apt/repo-signing-key.gpg
echo "deb [signed-by=/etc/apt/keyrings/mozilla.asc] https://packages.mozilla.org/apt mozilla main" > /etc/apt/sources.list.d/mozilla.list
printf 'Package: firefox*\nPin: origin packages.mozilla.org\nPin-Priority: 1001\n' > /etc/apt/preferences.d/mozilla
apt-get update; apt-get install -y firefox
for l in tr de fr es-es ru it pt-br; do apt-get install -y firefox-l10n-$l || true; done
W=/usr/share/backgrounds/jubatus; mkdir -p /var/lib/jubatus /opt/jubatus/icons
cp $W/Jubatus-Default-Wallpaper.png /var/lib/jubatus/wallpaper.png
printf 'x-console,org.kde.dolphin,firefox,x-settings\n/var/lib/jubatus/wallpaper.png\n%s\n/opt/jubatus/logo.png\n\nnisora\nauto\ne\nbeautiful\n' $W | nisora-distro
cat /etc/nisora/defaults.json || true
# Nisora'nin kendi (desteklenen) kurulum araci ile iskelet kullanici: acik tema; boylece canli ve kurulu sistemde ayni baslar
HOME=/etc/skel jubatus-pty-answer '1,2,1,1,1,1,1,1,1,1' -- nisora-setup || echo "UYARI: nisora-setup iskelet icin calismadi"
ls -R /etc/skel/.config/nisora 2>/dev/null | head -12 || true
TH=$(dpkg -L nisora nisora-sddm-theme 2>/dev/null | grep -E 'sddm.*/metadata.desktop$' | head -1)
if [ -n "$TH" ]; then TD=$(dirname "$TH"); case "$TD" in /usr/share/sddm/themes/*) ;; *) mkdir -p /usr/share/sddm/themes; ln -sfn "$TD" /usr/share/sddm/themes/nisora ;; esac; else echo "UYARI: Nisora SDDM temasi bulunamadi"; fi
for t in /usr/share/sddm/themes/*[Nn]isora*; do [ -d "$t" ] || continue
 convert /var/lib/jubatus/wallpaper.png $t/background.jpg
 printf '[Theme]\nCurrent=%s\nCursorTheme=breeze_cursors\nCursorSize=24\n' "$(basename $t)" > /etc/sddm.conf.d/10-jubatus.conf
done
if [ $G = wayland ]; then printf '[General]\nDisplayServer=wayland\nGreeterEnvironment=XCURSOR_THEME=breeze_cursors,XCURSOR_SIZE=24\n[Wayland]\nCompositorCommand=weston --shell=kiosk\n' > /etc/sddm.conf.d/00-greeter.conf; fi
for d in /opt/jubatus/pool/*.deb /opt/jubatus/extra/*.deb; do [ -f "$d" ] || continue; p=$(dpkg-deb -f $d Package); t=$(mktemp -d); dpkg-deb -x $d $t
 i=$(find $t -path '*icons*' \( -name '*.png' -o -name '*.svg' \) -printf '%s %p\n' | sort -nr | sed -n '1s/^[0-9]* //p')
 [ -n "$i" ] && cp "$i" /opt/jubatus/icons/$p.${i##*.}; rm -rf $t
done
for d in /opt/jubatus/pool/*.deb; do p=$(dpkg-deb -f $d Package); case $p in jubatus-*|strata-*|xyronix-*) echo $p;; esac; done > /opt/jubatus/optional.txt
rm -rf /opt/jubatus/pool
. /usr/share/jubatus/hook-extra.sh
cp /etc/sddm.conf.d/10-jubatus.conf /etc/sddm.conf 2>/dev/null || true
mkdir -p /opt/nisora/share/nisora/wallpapers; for f in /usr/share/backgrounds/jubatus/*.png; do cp "$f" "/opt/nisora/share/nisora/wallpapers/$(basename "$f" | tr ' ' '-')"; done
echo "Jubatus duvar kagitlari: $(ls /usr/share/backgrounds/jubatus | wc -l) adet (Nisora klasorune de kopyalandi)"
MD=$(dpkg -L calamares 2>/dev/null | grep '/modules/welcome/module.desc$' | head -1 | xargs -r dirname | xargs -r dirname || true)
[ -f "$MD/packagechooser/module.desc" ] || echo "UYARI: packagechooser modulu yok; Calamares otomatik guvenli yapilandirmayi kullanacak"
if [ -d /etc/calamares/modules/jubatus_desktops_install ]; then
  if [ -n "$MD" ]; then mv /etc/calamares/modules/jubatus_desktops_install "$MD"/; echo "Calamares modulleri tasindi: $MD"; else echo "UYARI: Calamares modul dizini bulunamadi"; fi
fi
echo 'GRUB_THEME=/usr/share/grub/themes/jubatus/theme.txt' >> /etc/default/grub.d/jubatus.cfg
systemctl enable jubatus-harden.service jubatus-live-login.service sddm
apt-get clean
update-initramfs -u; chk
