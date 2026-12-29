#!/bin/sh
# Hedef sistemde (chroot) çalışır: yalnızca canlı oturum ve kurulum araçlarını kaldırır
apt-get purge -y calamares live-boot live-boot-initramfs-tools live-config live-config-systemd || true
rm -f /var/lib/jubatus/harden-pending /etc/skel/Desktop/install.desktop /home/*/Desktop/install.desktop 
# giris ekraninda Nisora hazir gelsin (masaustu secildiyse sonraki modul bunu degistirir)
S=/usr/share/wayland-sessions/$(cat /etc/jubatus-session 2>/dev/null)
[ -f "$S" ] || S=/usr/share/xsessions/$(cat /etc/jubatus-session 2>/dev/null)
if [ -f "$S" ]; then mkdir -p /var/lib/sddm; printf '[Last]\nSession=%s\n' "$S" > /var/lib/sddm/state.conf; chown -R sddm:sddm /var/lib/sddm 2>/dev/null || true; fi
exit 0
