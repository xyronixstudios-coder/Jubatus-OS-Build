#!/bin/sh
# Disk doğrulaması: initramfs'e düşmeden, sistem açıldıktan sonra medyayı denetler.
cd /run/live/medium 2>/dev/null || exit 0
f=$(ls sha256sum.txt md5sum.txt 2>/dev/null | head -1)
[ -n "$f" ] || { echo "Checksum file not found / Sağlama dosyası yok" > /run/jubatus-checkdisc.result; exit 0; }
case $f in sha256*) c=sha256sum;; *) c=md5sum;; esac
echo "Verifying the medium, please wait... / Ortam doğrulanıyor, lütfen bekleyin..." > /dev/tty1 2>/dev/null
# grub_eltorito ISO yazilirken degisir (acilis bilgisi eklenir); listeden cikar
sed '\#boot/grub/grub_eltorito$#d' "$f" > /run/jubatus-checkdisc.list
if $c -c --quiet /run/jubatus-checkdisc.list > /run/jubatus-checkdisc.log 2>&1; then r="Disc OK / Disk sağlam"; else r="Disc CHECK FAILED / Disk doğrulaması BAŞARISIZ (see /run/jubatus-checkdisc.log)"; fi
echo "$r" > /run/jubatus-checkdisc.result; echo "$r" > /dev/tty1 2>/dev/null; sleep 3
exit 0
