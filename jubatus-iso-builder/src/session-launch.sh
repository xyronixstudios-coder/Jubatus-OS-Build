# SDDM Wayland oturum betiği /etc/profile'ı okur; Nisora XDG autostart okumadığı için Jubatus başlatıcısı buradan çalışır.
export QT_QPA_PLATFORMTHEME=kde XCURSOR_SIZE=24
# D-Bus ile baslatilan uygulamalar da ayni ortami gorsun
command -v dbus-update-activation-environment >/dev/null && dbus-update-activation-environment --systemd QT_QPA_PLATFORMTHEME XCURSOR_SIZE >/dev/null 2>&1
if [ "${XDG_SESSION_TYPE:-}" = wayland ] && [ -n "${XDG_RUNTIME_DIR:-}" ] && [ ! -e "$XDG_RUNTIME_DIR/.jubatus-launch" ]; then
  : > "$XDG_RUNTIME_DIR/.jubatus-launch"
  ( i=0; s=""; while [ $i -lt 90 ]; do s=$(ls "$XDG_RUNTIME_DIR" 2>/dev/null | grep -E '^wayland-[0-9]+$' | head -1); [ -n "$s" ] && break; i=$((i+1)); sleep 1; done
    [ -n "$s" ] && { sleep 5; WAYLAND_DISPLAY=$s /usr/local/bin/jubatus-session; } ) >/dev/null 2>&1 &
fi
