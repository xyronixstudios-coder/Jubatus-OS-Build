#!/bin/sh
# Tek kurulum kısayolu: masaüstü seçimi modülleri yüklüyse normal yapılandırma, değilse otomatik güvenli yapılandırma
d=$(find /usr/lib -path '*/calamares/modules/welcome/module.desc' 2>/dev/null | head -1)
md=$(dirname "$(dirname "$d")")
if [ -f "$md/packagechooser/module.desc" ] && [ -f "$md/jubatus_desktops_install/module.desc" ]; then exec calamares "$@"; fi
exec calamares -c /etc/calamares-safe "$@"
