#!/bin/bash
# Var olan ISO'nun GRUB menüsünü yeniden derlemeden onarır: sudo bash fix-iso-grub.sh out/ISO_ADI.iso
set -euo pipefail
ISO=$(realpath "$1"); HOOK=$(dirname "$(realpath "$0")")/grub.hook
command -v xorriso >/dev/null || apt-get install -y xorriso
T=$(mktemp -d); M=$(mktemp -d)
mount -o loop,ro "$ISO" "$M"; mkdir -p $T/live $T/boot/grub
for f in $(ls "$M/live"); do touch "$T/live/$f"; done
umount "$M"
(cd $T && sh "$HOOK" >/dev/null)
grep -A3 'Live Session"' $T/boot/grub/grub.cfg | head -4
xorriso -dev "$ISO" -boot_image any keep -map "$T/boot/grub/grub.cfg" /boot/grub/grub.cfg -commit
echo "Tamam: $ISO onarıldı"
