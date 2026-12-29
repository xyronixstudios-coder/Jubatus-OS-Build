# Jubatus: SDDM teması (sddm-theme-breeze), QML kendi kendini onarma ve ön test. hook.sh tarafından çalıştırılır.
fixqml() {  # uygulamayı ekransız çalıştırır, eksik QML modüllerinin paketini bulup kurar (en fazla 4 tur)
  local out miss m u p i
  for i in 1 2 3 4; do
    out=$(QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software timeout -k 3 25 dbus-run-session -- "$@" 2>&1 || true)
    pkill -f dbus-daemon 2>/dev/null || true; pkill -f sddm-greeter 2>/dev/null || true
    miss=$(printf '%s\n' "$out" | sed -n 's/.*module "\([^"]*\)" is not installed.*/\1/p' | sort -u)
    [ -n "$miss" ] || break
    for m in $miss; do
      u=$(printf '%s' "$m" | tr 'A-Z.' 'a-z-')
      while [ -n "$u" ]; do
        p="qml6-module-$u"
        if apt-cache policy "$p" 2>/dev/null | grep -q 'Candidate: [0-9]'; then apt-get install -y --no-install-recommends "$p" >/dev/null 2>&1 && echo "QML modulu kuruldu: $p (istenen: $m)"; break; fi
        case $u in *-*) u=${u%-*};; *) u="";; esac
      done
    done
  done
  printf '%s\n' "$out" | head -15
}
# SDDM temasi: Debian'in sddm-theme-breeze'i OLDUGU GIBI; yalnizca arka plan Jubatus duvar kagidi
AT=/usr/share/sddm/themes/breeze
for p in qml6-module-qtquick-virtualkeyboard libqt6svg6; do
  apt-get install -y --no-install-recommends $p >/dev/null 2>&1 || echo "UYARI: $p kurulamadi"
done
printf '[General]\ntype=image\nbackground=/var/lib/jubatus/wallpaper.png\n' > "$AT/theme.conf.user"
chmod 755 /var/lib/jubatus; chmod 644 /var/lib/jubatus/wallpaper.png
printf '[Theme]\nCurrent=breeze\nCursorTheme=breeze_cursors\nCursorSize=24\n' > /etc/sddm.conf.d/10-jubatus.conf
# GTK uygulamalarinda kucult / buyut / kapat dugmeleri
GC=$(command -v glib-compile-schemas || ls /usr/lib/*/glib-2.0/glib-compile-schemas 2>/dev/null | head -1 || true)
if [ -n "$GC" ]; then "$GC" /usr/share/glib-2.0/schemas; else echo "UYARI: glib-compile-schemas bulunamadi"; fi
# breeze temasinin bagimliligi plasma-workspace bir "Plasma" oturumu da getirir. Kurucuda KDE secilmedikce gizli kalsin.
for w in /usr/share/wayland-sessions/plasma*.desktop /usr/share/xsessions/plasma*.desktop; do
  if [ -e "$w" ]; then dpkg-divert --rename --divert "$w.disabled" --add "$w"; fi
done
# Nisora ve pencere yoneticisi "otomatik kurulmus" sayilip silinmesin
for p in nisora wayfire sddm brightnessctl; do apt-mark manual $p >/dev/null 2>&1 || true; done
SELF=/usr/share/jubatus/selftest.txt; mkdir -p /usr/share/jubatus
{ echo "== SDDM greeter: breeze"; if command -v sddm-greeter-qt6 >/dev/null; then fixqml sddm-greeter-qt6 --test-mode --theme "$AT"; else echo "sddm-greeter-qt6 yok"; fi; } > "$SELF" 2>&1 || true
cat "$SELF"
