#!/bin/bash
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/jubatus-session.lock"; flock -n 9 || exit 0
F=~/.config/jubatus; mkdir -p $F
/usr/local/bin/jubatus-hotkeys >/dev/null 2>&1 &
/usr/local/bin/jubatus-theme-watch >/dev/null 2>&1 &
if grep -q boot=live /proc/cmdline; then
  [ -s /run/jubatus-checkdisc.result ] && notify-send "Jubatus OS" "$(cat /run/jubatus-checkdisc.result)"
elif [ ! -e $F/done ]; then exec jubatus-wizard; fi
