#!/bin/sh
# Tek komutla tüm tanılama çıktısı: jubatus-diag
echo "=== Jubatus tanilama $(date +%F' '%T) | surum: $(cat /etc/jubatus-variant 2>/dev/null) | cekirdek: $(uname -r)"
echo "--- Plymouth"; plymouth-set-default-theme 2>&1 | head -2; cat /etc/plymouth/plymouthd.conf 2>/dev/null; echo "cmdline: $(cat /proc/cmdline)"; echo "dri: $(ls /dev/dri 2>&1 | tr '\n' ' ')"
sudo dmesg 2>/dev/null | grep -i -E 'plymouth|simpledrm|efifb|bochs|virtio_gpu|i915|amdgpu' | head -6
sudo journalctl -b --no-pager 2>/dev/null | grep -i plymouth | head -6
echo "--- SDDM"; cat /etc/sddm.conf.d/*.conf 2>/dev/null | head -14; echo "temalar: $(ls /usr/share/sddm/themes 2>&1 | tr '\n' ' ')"
sudo journalctl -b -u sddm --no-pager 2>/dev/null | grep -i -E 'theme|qml|error|fail' | tail -8
echo "--- Tema esitleme"; pgrep -a jubatus | head -5; echo "color-scheme: $(gsettings get org.gnome.desktop.interface color-scheme 2>&1) | imlec: $(gsettings get org.gnome.desktop.interface cursor-theme 2>&1) | QT_QPA_PLATFORMTHEME=$QT_QPA_PLATFORMTHEME"
grep -E '"mode"|themeName|"wallpaper"' ~/.config/nisora/config.json 2>/dev/null; tail -5 ~/.cache/jubatus/theme-watch.log 2>/dev/null
echo "--- nisora-setup gunlugu (son satirlar)"; tail -12 ~/.cache/jubatus/nisora-setup.log 2>/dev/null
echo "--- derleme oz-testi"; head -40 /usr/share/jubatus/selftest.txt 2>/dev/null
echo "--- duvar kagitlari: $(ls /usr/share/backgrounds/jubatus 2>&1 | tr '\n' ' ')"
echo "--- parlaklik"; ls /sys/class/backlight 2>&1; ls -l /sys/class/backlight/*/brightness 2>/dev/null; id -nG; brightnessctl -m 2>&1 | head -3
echo "--- tuslar"; grep -B1 -E 'KEY_(BRIGHTNESS|VOLUME)' ~/.config/nisora/wayfire.ini 2>/dev/null | head -12
echo "--- oturum"; echo "${XDG_CURRENT_DESKTOP:-?} $(cat /etc/jubatus-session 2>/dev/null)"; pgrep -af 'nisora|wayfire' | head -8
echo "--- apt"; ls /var/lib/apt/lists/*_Packages* 2>/dev/null | wc -l; grep -v '^#' /etc/apt/sources.list
