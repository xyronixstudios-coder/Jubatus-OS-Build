set -euo pipefail
command -v lb >/dev/null || { apt-get update && apt-get install -y imagemagick grub-common live-build debootstrap debian-archive-keyring zstd; }
cd /work
# Her seferinde chroot SIFIRDAN kurulur (bozuk durum kalmaz); indirilen paketler ve bootstrap cache'ten gelir
if [ "${QUICK:-0}" = 1 ] && [ -d chroot ] && [ -e .build/chroot_install-packages ]; then
  echo "QUICK: paketler korunuyor, yalnizca dosyalar ve betikler yeniden uygulanir (paket listesi degistiyse QUICK=0 kullanin)"
  rm -f .build/chroot_includes* .build/chroot_hooks* .build/binary_*; rm -rf binary
else lb clean || true; rm -rf config chroot binary .build; fi
D=$(date +%Y%m%d); A=/src/jubatus-assets; M=http://deb.debian.org/debian/
K="--linux-packages linux-image --linux-flavours amd64"; [ $V = rootfs ] && K="--linux-packages none"
lb config --mode debian --distribution trixie --architectures amd64 --archive-areas "main contrib non-free non-free-firmware" \
 --mirror-bootstrap $M --mirror-chroot $M --mirror-binary $M $K \
 --apt-recommends false --cache true --cache-packages true --cache-stages bootstrap \
 --apt-indices false --firmware-chroot false --firmware-binary false \
 --initramfs live-boot --initsystem systemd --debian-installer none --memtest memtest86+ \
 --binary-images iso-hybrid --bootloaders "grub-pc,grub-efi" --uefi-secure-boot enable \
 --iso-volume "JUBATUS_3_${V^^}" --chroot-squashfs-compression-type zstd --chroot-squashfs-compression-level $([ "${FAST:-0}" = 1 ] && echo 3 || echo 19) --iso-publisher "Xyronix Studios" --iso-application "Jubatus OS 3.0 $V"
BASE="sudo network-manager wpasupplicant wireless-regdb ca-certificates curl wget locales apparmor ufw unattended-upgrades systemd-zram-generator nano lynis fastfetch gnome-themes-extra libpam-tmpdir apt-listchanges apt-show-versions acct sysstat amd64-microcode intel-microcode dbus-user-session libpam-systemd"
BOOT="firmware-amd-graphics firmware-intel-graphics firmware-misc-nonfree firmware-iwlwifi firmware-realtek firmware-atheros firmware-brcm80211 initramfs-tools plymouth plymouth-themes shim-signed grub-efi-amd64-signed grub-efi-amd64-bin grub-pc-bin grub2-common efibootmgr os-prober ntfs-3g cryptsetup parted dosfstools e2fsprogs squashfs-tools rsync"
LIVE="live-boot live-boot-initramfs-tools live-config live-config-systemd user-setup"
L=config/package-lists/jubatus.list.chroot; echo $BASE > $L
[ $V != rootfs ] && echo $BOOT $LIVE >> $L
[ $V = tui ] && echo whiptail console-setup earlyoom >> $L
if [ $V = gui ]; then cat >> $L <<L
sddm weston pipewire pipewire-pulse wireplumber polkitd pkexec libgl1-mesa-dri mesa-vulkan-drivers xdg-utils
calamares qml6-module-qtquick qml6-module-qtquick-window btrfs-progs python3-pyqt6 imagemagick python3-pyqt6.qtqml python3-pyqt6.qtquick qml6-module-qtquick-controls qml6-module-qtquick-layouts qml6-module-qtquick-templates qml6-module-qtquick-dialogs breeze-cursor-theme sddm-theme-breeze kde-style-breeze plasma-integration gnome-system-monitor brightnessctl libnotify-bin libglib2.0-bin xdg-desktop-portal-gtk dbus-bin xdg-user-dirs libportal1 libportal-gtk4-1 qt6-gtk-platformtheme exfatprogs earlyoom python3-venv python3-pip python3-pil.imagetk fail2ban auditd rkhunter debsums needrestart libpam-pwquality libinput-tools python3-gi gir1.2-gtk-3.0 gir1.2-gtk-4.0 gir1.2-webkit2-4.1 gir1.2-webkit-6.0
dolphin kate gwenview okular ark kcalc kio-extras breeze-icon-theme qt6ct papirus-icon-theme
pavucontrol btop partitionmanager vlc fonts-inter fonts-noto-core fonts-noto-color-emoji
L
 [ "${GREETER:-wayland}" = x11 ] && echo "xserver-xorg-core xserver-xorg-input-libinput xserver-xorg-video-fbdev xauth x11-xserver-utils" >> $L
fi
I=config/includes.chroot
mkdir -p $I/etc/{apt/preferences.d,apt/apt.conf.d,sysctl.d,systemd/journald.conf.d,initramfs-tools/conf.d,xdg/fastfetch,skel/.config/fastfetch,sddm.conf.d} $I/opt/jubatus/pool $I/usr/share/jubatus $I/usr/local/bin
mkdir -p $I/etc/dpkg/dpkg.cfg.d; printf 'path-exclude=/usr/share/doc/*\npath-include=/usr/share/doc/*/copyright\npath-exclude=/usr/share/man/*\npath-exclude=/usr/share/info/*\n' > $I/etc/dpkg/dpkg.cfg.d/01-slim
 echo $V > $I/etc/jubatus-variant; echo ${GREETER:-wayland} > $I/etc/jubatus-greeter
printf 'Package: snapd\nPin: release *\nPin-Priority: -1\n' > $I/etc/apt/preferences.d/nosnap
printf '[zram0]\nzram-size = min(ram / 2, 4096)\ncompression-algorithm = zstd\n' > $I/etc/systemd/zram-generator.conf
printf 'vm.swappiness=100\nvm.page-cluster=0\nvm.vfs_cache_pressure=50\n' > $I/etc/sysctl.d/90-jubatus.conf
printf '[Journal]\nSystemMaxUse=200M\n' > $I/etc/systemd/journald.conf.d/jubatus.conf
echo FRAMEBUFFER=y > $I/etc/initramfs-tools/conf.d/splash
mkdir -p $I/etc/profile.d $I/etc/systemd/system.conf.d $I/etc/systemd/system/apt-daily.service.d $I/etc/systemd/system/apt-daily-upgrade.service.d
printf 'vm.dirty_ratio=15\nvm.dirty_background_ratio=5\nkernel.nmi_watchdog=0\nnet.core.default_qdisc=fq\nnet.ipv4.tcp_congestion_control=bbr\n' >> $I/etc/sysctl.d/90-jubatus.conf
printf '[Manager]\nDefaultTimeoutStopSec=15s\nDefaultTimeoutStartSec=45s\n' > $I/etc/systemd/system.conf.d/jubatus.conf
printf 'export PATH="$PATH:/usr/local/sbin:/usr/sbin:/sbin"\n' > $I/etc/profile.d/jubatus-path.sh
mkdir -p $I/etc/gtk-3.0 $I/etc/gtk-4.0; cp /builder/src/gtk/settings.ini $I/etc/gtk-3.0/settings.ini; cp /builder/src/gtk/settings.ini $I/etc/gtk-4.0/settings.ini
install -m755 /builder/src/checkdisc.sh $I/usr/local/bin/jubatus-checkdisc
printf '[Unit]\nDescription=Jubatus disc integrity check\nConditionKernelCommandLine=jubatus.checkdisc=1\nAfter=live-config.service\nBefore=sddm.service getty@tty1.service\n[Service]\nType=oneshot\nExecStart=/usr/local/bin/jubatus-checkdisc\nTimeoutStartSec=900\n[Install]\nWantedBy=multi-user.target\n' > $I/etc/systemd/system/jubatus-checkdisc.service
mkdir -p $I/etc/modprobe.d $I/etc/security/limits.d $I/etc/NetworkManager/dispatcher.d
printf 'kernel.kptr_restrict=2\nkernel.dmesg_restrict=1\nkernel.unprivileged_bpf_disabled=1\nnet.core.bpf_jit_harden=2\nkernel.yama.ptrace_scope=1\nkernel.sysrq=0\nfs.protected_hardlinks=1\nfs.protected_symlinks=1\nfs.protected_fifos=2\nfs.protected_regular=2\nfs.suid_dumpable=0\nnet.ipv4.conf.all.rp_filter=1\nnet.ipv4.conf.default.rp_filter=1\nnet.ipv4.conf.all.accept_redirects=0\nnet.ipv4.conf.default.accept_redirects=0\nnet.ipv6.conf.all.accept_redirects=0\nnet.ipv6.conf.default.accept_redirects=0\nnet.ipv4.conf.all.send_redirects=0\nnet.ipv4.conf.default.send_redirects=0\nnet.ipv4.conf.all.accept_source_route=0\nnet.ipv6.conf.all.accept_source_route=0\nnet.ipv4.conf.all.log_martians=1\nnet.ipv4.tcp_syncookies=1\nnet.ipv4.icmp_echo_ignore_broadcasts=1\n' > $I/etc/sysctl.d/91-jubatus-hardening.conf
printf 'install dccp /bin/false\ninstall sctp /bin/false\ninstall rds /bin/false\ninstall tipc /bin/false\n' > $I/etc/modprobe.d/jubatus-hardening.conf
printf '* hard core 0\n' > $I/etc/security/limits.d/10-jubatus-nocore.conf
cp $A/etc/issue $I/etc/issue.net
cat > $I/etc/NetworkManager/dispatcher.d/90-jubatus-aptupdate <<'S'
#!/bin/sh
case "$2" in up|connectivity-change) ;; *) exit 0;; esac
[ "$2" = connectivity-change ] && [ "$CONNECTIVITY_STATE" != FULL ] && exit 0
systemctl start --no-block jubatus-apt-lists.service
S
chmod 755 $I/etc/NetworkManager/dispatcher.d/90-jubatus-aptupdate
for u in apt-daily apt-daily-upgrade; do printf '[Unit]\nConditionKernelCommandLine=!boot=live\n' > $I/etc/systemd/system/$u.service.d/live.conf; done
cp $A/etc/{issue,lsb-release,motd,os-release} $I/etc/
cp $A/jubatus-os-fastfetch-logo-and-config/JubatusOS.txt $I/usr/share/jubatus/logo.txt
cp /builder/src/fastfetch.jsonc $I/etc/xdg/fastfetch/config.jsonc; cp /builder/src/fastfetch.jsonc $I/etc/skel/.config/fastfetch/config.jsonc
mkdir -p $I/usr/share/jubatus/plymouth; cp /builder/src/plymouth/* $I/usr/share/jubatus/plymouth/
convert $A/icons/logo.png -strip -resize 180x180 PNG32:$I/usr/share/jubatus/plymouth/logo.png
install -m755 /builder/src/apt-refresh.sh $I/usr/local/bin/jubatus-apt-refresh
for c in apt apt-get; do install -m755 /builder/src/apt-wrapper.sh $I/usr/local/bin/$c; done
cp /builder/src/jubatus-apt-lists.service /builder/src/jubatus-apt-lists.timer $I/etc/systemd/system/
if [ $V = gui ]; then
 for f in /src/packages/*.deb; do case "$f" in *xyronix-ai*) ;; *) cp "$f" $I/opt/jubatus/pool/ ;; esac; done
 mkdir -p $I/opt/jubatus/extra; X=$(ls /src/packages/xyronix-ai_*.deb | head -1)
 if [ -n "${XYRONIX_URL:-}" ]; then printf '{"url":"%s","sha256":"%s"}\n' "$XYRONIX_URL" "$(sha256sum "$X" | cut -d' ' -f1)" > $I/opt/jubatus/online.json; else cp "$X" $I/opt/jubatus/extra/; fi
 mkdir -p $I/opt/jubatus/harden $I/usr/share/backgrounds/jubatus $I/usr/share/grub/themes/jubatus $I/etc/calamares $I/etc/xdg/autostart $I/etc/skel/.config/nisora $I/etc/skel/Desktop $I/etc/systemd/system
 cp -r /harden/. $I/opt/jubatus/harden/
 cp $A/backgrounds/* $I/usr/share/backgrounds/jubatus/
 cp -r $A/grub-theme/. $I/usr/share/grub/themes/jubatus/
 mkdir -p $I/usr/share/grub/themes/jubatus/icons; [ -e $I/usr/share/grub/themes/jubatus/icons/unknown.png ] || convert -size 32x32 xc:none PNG32:$I/usr/share/grub/themes/jubatus/icons/unknown.png; [ -e $I/usr/share/grub/themes/jubatus/icons/jubatus.png ] || cp $I/usr/share/grub/themes/jubatus/icons/unknown.png $I/usr/share/grub/themes/jubatus/icons/jubatus.png
 find $I/usr/share/grub/themes/jubatus -name '*.png' -exec sh -c 'for f; do convert "$f" -strip PNG32:"$f.tmp" && mv "$f.tmp" "$f"; done' _ {} +
 cp $A/icons/logo.png $I/opt/jubatus/logo.png
 cp -r /builder/calamares/. $I/etc/calamares/; cp $A/icons/logo.png $I/etc/calamares/branding/jubatus/logo.png
 if [ "${DESKTOPS:-1}" = 0 ]; then sed -i 's/ jubatus_desktops_install,//; s/ packagechooser@jubatus_desktops,//' $I/etc/calamares/settings.conf; rm -rf $I/etc/calamares/modules/jubatus_desktops_install $I/etc/calamares/modules/packagechooser_jubatus_desktops.conf $I/etc/calamares/modules/desktop-icons
 else cp $A/icons/Nisora-Logo.png $I/etc/calamares/modules/desktop-icons/nisora.png 2>/dev/null || cp $A/icons/logo.png $I/etc/calamares/modules/desktop-icons/nisora.png; fi
 B=$I/etc/calamares/branding/jubatus; i=1
 for w in Jubatus-Default-Wallpaper Jubatus-Dark-Wallpaper Jubatus-Bright-Horizon Jubatus-Glass; do convert "$A/backgrounds/$w.png" -resize 1600x -quality 85 $B/s$i.jpg; i=$((i+1)); done
 install -m755 /builder/src/post-install.sh $I/usr/local/bin/jubatus-post-install
 for d in Desktop Documents Downloads Music Pictures Videos Templates Public; do mkdir -p $I/etc/skel/$d; touch $I/etc/skel/$d/.keep; done
 printf 'XDG_DESKTOP_DIR="$HOME/Desktop"\nXDG_DOWNLOAD_DIR="$HOME/Downloads"\nXDG_TEMPLATES_DIR="$HOME/Templates"\nXDG_PUBLICSHARE_DIR="$HOME/Public"\nXDG_DOCUMENTS_DIR="$HOME/Documents"\nXDG_MUSIC_DIR="$HOME/Music"\nXDG_PICTURES_DIR="$HOME/Pictures"\nXDG_VIDEOS_DIR="$HOME/Videos"\n' > $I/etc/skel/.config/user-dirs.dirs
 mkdir -p $I/usr/share/icons/default; printf '[Icon Theme]\nInherits=breeze_cursors\n' > $I/usr/share/icons/default/index.theme
 printf 'XCURSOR_SIZE=24\nQT_QPA_PLATFORMTHEME=kde\n' > $I/etc/environment
 for f in wizard:wizard.py helper:helper.py session:session.sh; do cp /builder/src/${f#*:} $I/usr/local/bin/jubatus-${f%:*}; done
 install -m644 /builder/src/hook-extra.sh $I/usr/share/jubatus/hook-extra.sh; install -m755 /builder/src/diag.sh $I/usr/local/bin/jubatus-diag; install -m755 /builder/src/pty-answer.py $I/usr/local/bin/jubatus-pty-answer; install -m755 /builder/src/calamares-launch.sh $I/usr/local/bin/jubatus-calamares; install -m755 /builder/src/theme-watch.py $I/usr/local/bin/jubatus-theme-watch; install -m755 /builder/src/plymouth-test.sh $I/usr/local/bin/jubatus-plymouth-test; install -m755 /builder/src/theme-sync.sh $I/usr/local/bin/jubatus-theme-sync; install -m755 /builder/src/hotkeys.py $I/usr/local/bin/jubatus-hotkeys; install -m755 /builder/src/jubatus-key.sh $I/usr/local/bin/jubatus-key
 mkdir -p $I/etc/udev/rules.d $I/usr/share/glib-2.0/schemas $I/etc/xdg-desktop-portal
 cp /builder/src/90-jubatus-backlight.rules $I/etc/udev/rules.d/
 printf "[org.gnome.desktop.wm.preferences]\nbutton-layout='appmenu:minimize,maximize,close'\n" > $I/usr/share/glib-2.0/schemas/90_jubatus.gschema.override
 printf '[preferred]\ndefault=gtk\n' > $I/etc/xdg-desktop-portal/portals.conf
 ln -s /usr/bin/gnome-system-monitor $I/usr/local/bin/plasma-systemmonitor
 chmod 755 $I/usr/local/bin/jubatus-*; touch $I/etc/skel/.config/nisora/setup-done
 install -m644 /builder/src/session-launch.sh $I/etc/profile.d/jubatus-session.sh
 printf '[Desktop Entry]\nType=Application\nName=Install Jubatus OS\nName[tr]=Jubatus OS Kur\nExec=sudo -E /usr/local/bin/jubatus-calamares\nIcon=/opt/jubatus/logo.png\n' > $I/etc/skel/Desktop/install.desktop; chmod 755 $I/etc/skel/Desktop/install.desktop
 mkdir -p $I/etc/calamares-safe; sed 's/ jubatus_desktops_install,//; s/ packagechooser@jubatus_desktops,//' $I/etc/calamares/settings.conf > $I/etc/calamares-safe/settings.conf
 ln -s /etc/calamares/branding $I/etc/calamares-safe/branding; ln -s /etc/calamares/modules $I/etc/calamares-safe/modules
 printf '[Unit]\nConditionPathExists=/var/lib/jubatus/harden-pending\nConditionKernelCommandLine=!boot=live\n[Service]\nType=oneshot\nNice=15\nEnvironment=DEBIAN_FRONTEND=noninteractive APT_LISTCHANGES_FRONTEND=none APT_LISTBUGS_FRONTEND=none\nTimeoutStartSec=5400\nWorkingDirectory=/opt/jubatus/harden\nExecStart=/bin/sh -c "if command -v jubatus-protocol >/dev/null; then exec jubatus-protocol harden --yes; else exec bash ./install.sh --harden --yes; fi"\nExecStartPost=/bin/rm /var/lib/jubatus/harden-pending\n[Install]\nWantedBy=multi-user.target\n' > $I/etc/systemd/system/jubatus-harden.service
cat > $I/usr/local/bin/jubatus-live-login <<'S'
#!/bin/sh
s=$(cat /etc/jubatus-session)
mkdir -p /etc/sddm.conf.d
printf '[Autologin]\nUser=jubatus\nSession=%s\nRelogin=false\n' "$s" | tee /etc/sddm.conf /etc/sddm.conf.d/99-live.conf >/dev/null
logger -t jubatus-live-login "autologin: user=jubatus session=$s"
S
 chmod 755 $I/usr/local/bin/jubatus-live-login
 printf '[Unit]\nConditionKernelCommandLine=boot=live\nAfter=live-config.service\nBefore=sddm.service display-manager.service\n[Service]\nType=oneshot\nExecStart=/usr/local/bin/jubatus-live-login\n[Install]\nWantedBy=multi-user.target\n' > $I/etc/systemd/system/jubatus-live-login.service
else cp /src/packages/jubatus-forge_*.deb $I/opt/jubatus/pool/; fi
if [ $V = tui ]; then
 install -m755 /builder/src/tui-install.sh $I/usr/local/bin/jubatus-install; mkdir -p $I/etc/default
 printf 'CHARMAP="UTF-8"\nCODESET="Lat15"\nFONTFACE="Fixed"\nFONTSIZE="8x16"\n' > $I/etc/default/console-setup
 cat > $I/etc/profile.d/jubatus-tui.sh <<'S'
if [ "$(tty 2>/dev/null)" = /dev/tty1 ] && grep -q boot=live /proc/cmdline && [ -z "$JUBATUS_TUI" ]; then export JUBATUS_TUI=1; sudo /usr/local/bin/jubatus-install; fi
S
fi
mkdir -p config/includes.binary/boot/grub/live
sh /builder/src/mkgrubtheme.sh $V config/includes.binary/boot/grub/live $A
mkdir -p config/hooks/normal
cp /builder/hook.sh config/hooks/normal/9000-jubatus.hook.chroot; sed "s/__V__/$V/" /builder/grub.hook > config/hooks/normal/9000-grub.hook.binary; chmod +x config/hooks/normal/*
N=jubatus-os-3.0-cheetah-$V-amd64-$D
if [ $V = rootfs ]; then
 lb bootstrap; lb chroot
 tar --numeric-owner --xattrs -C chroot -I 'zstd -19 -T0' -cf /out/$N.tar.zst .; F=$N.tar.zst
else lb build 2>&1 | tee /out/build-$V.log; cp ./*.iso /out/$N.iso; F=$N.iso
 echo "--- En yavas asamalar (sn):"; prev=""; pn=""
 while read -r d tm s; do n=$(date -d "$d $tm" +%s); [ -n "$prev" ] && echo "$((n-prev)) $pn"; prev=$n; pn=$s; done < <(grep -E '^\[20' /out/build-$V.log | sed -E 's/^\[([0-9-]+) ([0-9:]+)\] lb ([^ ]+).*/\1 \2 \3/') | sort -rn | head -8 || true
fi
cd /out && sha256sum $F > $F.sha256
