#!/bin/bash
# Jubatus OS - TUI kurulum sihirbazı / TUI installer (Türkçe, English)
[ "$(id -u)" = 0 ] || exec sudo "$0" "$@"
setupcon --force >/dev/null 2>&1 || true
export NEWT_COLORS='root=,black window=,black border=yellow,black title=yellow,black button=black,yellow actbutton=black,yellow checkbox=white,black actcheckbox=black,yellow entry=white,black label=white,black listbox=white,black actlistbox=black,yellow sellistbox=black,yellow actsellistbox=black,yellow textbox=white,black acttextbox=white,black'
BT="Jubatus OS 3.0"; LOG=/tmp/jubatus-install.log; MNT=${MNT:-/mnt/jubatus-target}; : > "$LOG"
W() { whiptail --title "$BT" "$@" 3>&1 1>&2 2>&3; }
L=$(W --menu "Language / Dil" 12 50 2 tr "Türkçe" en "English") || exit 0
t() { if [ "$L" = tr ]; then printf '%s' "$1"; else printf '%s' "$2"; fi; }
msg() { W --msgbox "$1" 14 74; }
while :; do
  c=$(W --menu "$(t 'Ne yapmak istersiniz?' 'What would you like to do?')" 15 64 4 \
     install "$(t 'Jubatus OS kur' 'Install Jubatus OS')" shell "$(t 'Komut satırı' 'Command line')" \
     reboot "$(t 'Yeniden başlat' 'Reboot')" poweroff "$(t 'Kapat' 'Power off')") || c=shell
  case $c in shell) exit 0;; reboot) reboot; exit 0;; poweroff) poweroff; exit 0;; install) break;; esac
done
if ! nm-online -q -t 8; then
  if W --yesno "$(t 'İnternet bağlantısı yok. Wi-Fi ayarlamak ister misiniz? (Paket kurmak için gerekir)' 'No internet connection. Set up Wi-Fi now? (Needed to install packages)')" 10 64; then nmtui-connect; fi
fi
live=$(findmnt -no SOURCE /run/live/medium 2>/dev/null | head -1); [ -n "$live" ] && live=$(lsblk -no PKNAME "$live" 2>/dev/null | head -1)
opts=(); while read -r n sz m; do [ -n "$n" ] || continue; [ "$n" = "$live" ] && continue; case $n in zram*) continue;; esac; opts+=("/dev/$n" "$sz $m"); done < <(lsblk -dno NAME,SIZE,MODEL -e 2,7,11)
[ ${#opts[@]} -gt 0 ] || { msg "$(t 'Kurulacak disk bulunamadı.' 'No disk found to install on.')"; exit 1; }
D=$(W --menu "$(t 'Hedef disk (TÜM VERİ SİLİNİR)' 'Target disk (ALL DATA WILL BE ERASED)')" 18 72 8 "${opts[@]}") || exit 0
K=$(W --menu "$(t 'Klavye düzeni' 'Keyboard layout')" 16 50 8 tr "Türkçe Q" us English de Deutsch fr Français es Español ru Русский it Italiano pt Português) || exit 0
if [ "$L" = tr ]; then LCN=tr_TR.UTF-8; TZD=Europe/Istanbul; else LCN=en_US.UTF-8; TZD=UTC; fi
while :; do TZ_=$(W --inputbox "$(t 'Saat dilimi (örn. Europe/Istanbul)' 'Time zone (e.g. Europe/Berlin)')" 10 60 "$TZD") || exit 0; [ -e "/usr/share/zoneinfo/$TZ_" ] && break; msg "$(t 'Geçersiz saat dilimi.' 'Invalid time zone.')"; done
while :; do H=$(W --inputbox "$(t 'Bilgisayar adı' 'Computer name')" 10 60 jubatus-os) || exit 0; [[ $H =~ ^[a-z0-9][a-z0-9-]*$ ]] && break; msg "$(t 'Yalnızca küçük harf, rakam ve tire kullanın.' 'Use only lowercase letters, digits and dashes.')"; done
while :; do U=$(W --inputbox "$(t 'Kullanıcı adı' 'Username')" 10 60) || exit 0; [[ $U =~ ^[a-z][a-z0-9_-]*$ ]] && break; msg "$(t 'Geçersiz kullanıcı adı (küçük harfle başlamalı).' 'Invalid username (start with a lowercase letter).')"; done
while :; do P1=$(W --passwordbox "$(t 'Parola' 'Password')" 10 60) || exit 0; P2=$(W --passwordbox "$(t 'Parolayı tekrar girin' 'Repeat the password')" 10 60) || exit 0; [ -n "$P1" ] && [ "$P1" = "$P2" ] && break; msg "$(t 'Parolalar boş olamaz ve eşleşmelidir.' 'Passwords must match and not be empty.')"; done
W --defaultno --yesno "$(t "$D diski TAMAMEN silinecek. Devam edilsin mi?" "$D will be COMPLETELY erased. Continue?")" 10 64 || exit 0
P=$D; case $D in *[0-9]) P=${D}p;; esac
c() { chroot "$MNT" "$@"; }
install_all() {
  set -eE; exec 4>&1 1>>"$LOG" 2>&1; trap 'echo "HATA satir $LINENO: $BASH_COMMAND" >&2' ERR
  p() { printf 'XXX\n%s\n%s\nXXX\n' "$1" "$2" >&4; }
  umount -R "$MNT" 2>/dev/null || true
  p 3 "$(t 'Disk bölümleniyor' 'Partitioning disk')"
  wipefs -af "$D"
  parted -s "$D" mklabel gpt mkpart bios 1MiB 3MiB set 1 bios_grub on mkpart esp fat32 3MiB 515MiB set 2 esp on mkpart root ext4 515MiB 100%
  partprobe "$D" || true; udevadm settle; sleep 2
  p 10 "$(t 'Dosya sistemleri oluşturuluyor' 'Creating file systems')"
  mkfs.vfat -F32 "${P}2"; mkfs.ext4 -F -L jubatus "${P}3"
  mkdir -p "$MNT"; mount "${P}3" "$MNT"; mkdir -p "$MNT/boot/efi"; mount "${P}2" "$MNT/boot/efi"
  p 15 "$(t 'Sistem dosyaları kopyalanıyor (birkaç dakika sürer)' 'Copying system files (takes a few minutes)')"
  unsquashfs -f -d "$MNT" /run/live/medium/live/filesystem.squashfs
  p 70 "$(t 'Sistem yapılandırılıyor' 'Configuring the system')"
  for d in dev proc sys run; do mkdir -p "$MNT/$d"; mount --rbind "/$d" "$MNT/$d"; mount --make-rslave "$MNT/$d"; done
  printf 'UUID=%s / ext4 defaults 0 1\nUUID=%s /boot/efi vfat umask=0077 0 2\n' "$(blkid -s UUID -o value "${P}3")" "$(blkid -s UUID -o value "${P}2")" > "$MNT/etc/fstab"
  echo "$H" > "$MNT/etc/hostname"; printf '127.0.0.1 localhost\n127.0.1.1 %s\n' "$H" > "$MNT/etc/hosts"
  ln -sf "/usr/share/zoneinfo/$TZ_" "$MNT/etc/localtime"; echo "$TZ_" > "$MNT/etc/timezone"
  grep -q "^$LCN UTF-8" "$MNT/etc/locale.gen" || { sed -i "s/^# *$LCN UTF-8/$LCN UTF-8/" "$MNT/etc/locale.gen"; grep -q "^$LCN UTF-8" "$MNT/etc/locale.gen" || echo "$LCN UTF-8" >> "$MNT/etc/locale.gen"; }
  c locale-gen; c update-locale "LANG=$LCN"
  mkdir -p "$MNT/etc/default"
  printf 'XKBMODEL="pc105"\nXKBLAYOUT="%s"\nXKBVARIANT=""\nXKBOPTIONS=""\nBACKSPACE="guess"\n' "$K" > "$MNT/etc/default/keyboard"
  : > "$MNT/etc/machine-id"
  p 78 "$(t 'Kullanıcı oluşturuluyor' 'Creating the user')"
  G=""; for g in sudo audio video plugdev netdev; do c getent group "$g" >/dev/null && G="$G,$g" || true; done
  c useradd -m -s /bin/bash -G "${G#,}" "$U"; printf '%s:%s\n' "$U" "$P1" | c chpasswd
  p 84 "$(t 'Canlı oturum bileşenleri kaldırılıyor' 'Removing live-session components')"
  c apt-get purge -y live-boot live-boot-initramfs-tools live-config live-config-systemd || true
  p 90 "$(t 'Önyükleyici kuruluyor' 'Installing the bootloader')"
  if [ -d /sys/firmware/efi ]; then
    c grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=jubatus --uefi-secure-boot --recheck || true
    c grub-install --target=x86_64-efi --efi-directory=/boot/efi --removable --uefi-secure-boot --no-nvram
  else
    c grub-install --target=i386-pc --recheck "$D"
  fi
  c update-initramfs -u -k all; c update-grub
  p 94 "$(t 'Paket listeleri indiriliyor' 'Downloading package lists')"
  # ag yoksa kurulum yine tamamlanir; kurulu sistem ilk baglantida kendisi indirir
  if nm-online -q -t 5; then cp -L /etc/resolv.conf "$MNT/etc/resolv.conf" 2>/dev/null || true; c /usr/local/bin/jubatus-apt-refresh -f || true; fi
  # Wi-Fi ayari kurulu sisteme de tasinsin
  if [ -d /etc/NetworkManager/system-connections ]; then mkdir -p "$MNT/etc/NetworkManager/system-connections"; cp -a /etc/NetworkManager/system-connections/. "$MNT/etc/NetworkManager/system-connections/"; fi
  p 98 "$(t 'Tamamlanıyor' 'Finishing')"
  : > /tmp/jinst.ok; sync; umount -R "$MNT" 2>/dev/null || umount -Rl "$MNT" 2>/dev/null || true
}
rm -f /tmp/jinst.rc /tmp/jinst.ok
( trap 'echo $? > /tmp/jinst.rc' EXIT; install_all ) | whiptail --title "$BT" --gauge "$(t 'Jubatus OS kuruluyor...' 'Installing Jubatus OS...')" 8 74 0
if [ ! -e /tmp/jinst.ok ]; then W --scrolltext --msgbox "$(t 'Kurulum BAŞARISIZ oldu. Günlük: ' 'Installation FAILED. Log: ')$LOG\n\n$(grep 'HATA satir' "$LOG" | tail -n 3)\n\n$(tail -n 40 "$LOG")" 22 90; exit 1; fi
W --yesno "$(t 'Kurulum tamamlandı. Şimdi yeniden başlatılsın mı? (Kurulum ortamını çıkarın.)' 'Installation complete. Reboot now? (Remove the installation media.)')" 10 64 && reboot
exit 0
