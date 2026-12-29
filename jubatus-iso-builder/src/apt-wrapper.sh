#!/bin/sh
# apt / apt-get onune gecer: "install" istenen paket listede yoksa once listeleri yeniler.
real=/usr/bin/$(basename "$0")
if [ "$(id -u)" = 0 ] && [ -d /run/systemd/system ]; then
  cmd=""; need=0
  for a in "$@"; do
    case $a in
      -*) ;;
      *) if [ -z "$cmd" ]; then cmd=$a; [ "$cmd" = install ] || break
         else case $a in */*) ;; *) apt-cache show "${a%%=*}" >/dev/null 2>&1 || need=1 ;; esac; fi ;;
    esac
  done
  [ "$need" = 1 ] && /usr/local/bin/jubatus-apt-refresh -f
fi
exec "$real" "$@"
