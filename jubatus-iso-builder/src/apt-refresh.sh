#!/bin/sh
# Paket listeleri yoksa indirir (root). ISO'da listeler bulunmaz; "Unable to locate package" bunun sonucudur.
# -f: listeler olsa da yenile
have() { ls /var/lib/apt/lists/*_Packages* >/dev/null 2>&1; }
if [ ! -e /var/lib/jubatus/sources-written ]; then
  printf 'deb http://deb.debian.org/debian trixie main contrib non-free non-free-firmware\ndeb http://deb.debian.org/debian trixie-updates main contrib non-free non-free-firmware\ndeb http://security.debian.org/debian-security trixie-security main contrib non-free non-free-firmware\n' > /etc/apt/sources.list
  mkdir -p /var/lib/jubatus; : > /var/lib/jubatus/sources-written
fi
[ "$1" != -f ] && have && exit 0
for i in 1 2 3; do
  apt-get -o DPkg::Lock::Timeout=120 -o Acquire::Retries=3 update && have && exit 0
  sleep 5
done
echo "Jubatus: paket listesi indirilemedi. Internet baglantisini kontrol edin (Wi-Fi icin: nmtui)." >&2
echo "Jubatus: could not download package lists. Check your connection (Wi-Fi: nmtui)." >&2
exit 1
