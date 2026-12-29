# Seçilen masaüstlerini hedef sisteme kurar. HİÇBİR durumda kurulumu başarısız saymaz.
import os, socket, shutil, libcalamares

PK = {"kde": ["plasma-desktop"], "gnome": ["gnome-core"], "xfce": ["xfce4"], "lxqt": ["lxqt-core"],
      "lxde": ["lxde-core"], "mate": ["mate-desktop-environment-core"], "cinnamon": ["cinnamon"]}
SES = {"kde": ["plasma.desktop"], "gnome": ["gnome.desktop", "gnome-wayland.desktop"], "xfce": ["xfce.desktop"],
       "lxqt": ["lxqt.desktop"], "lxde": ["LXDE.desktop"], "mate": ["mate.desktop"], "cinnamon": ["cinnamon.desktop"]}

def pretty_name():
    return "Installing selected desktops"

def online():
    try:
        socket.create_connection(("deb.debian.org", 80), 5).close(); return True
    except OSError:
        return False

def run():
    try:
        gs = libcalamares.globalstorage
        root = gs.value("rootMountPoint")
        raw = gs.value("packagechooser_jubatus_desktops") or ""
        if not raw:
            try:
                for k in gs.keys():
                    if str(k).startswith("packagechooser"): raw = gs.value(k) or raw
            except Exception: pass
        raw = raw.split(",") if isinstance(raw, str) else list(raw)
        sel = [d.strip() for d in raw if d.strip() in PK]
        os.makedirs(root + "/var/lib/jubatus", exist_ok=True)
        open(root + "/var/lib/jubatus/desktops.txt", "w").write("\n".join(sel) + ("\n" if sel else ""))
        if not sel: return None
        done = []
        if online():
            try:
                rc = root + "/etc/resolv.conf"
                if os.path.islink(rc) or not os.path.exists(rc): 
                    if os.path.lexists(rc): os.remove(rc)
                    shutil.copy("/etc/resolv.conf", rc)
            except OSError: pass
            libcalamares.utils.target_env_call(["apt-get", "update"])
            for d in sel:
                if libcalamares.utils.target_env_call(["apt-get", "install", "-y", "-o", "APT::Install-Recommends=true"] + PK[d]) == 0:
                    done.append(d)
        # KDE seçilip kurulduysa gizlenen Plasma oturumunu geri aç
        if "kde" in done:
            libcalamares.utils.target_env_call(["sh", "-c", 'for w in /usr/share/wayland-sessions/plasma*.desktop.disabled /usr/share/xsessions/plasma*.desktop.disabled; do [ -e "$w" ] && dpkg-divert --rename --remove "${w%.disabled}"; done; true'])
        # giriş ekranında ilk seçilen masaüstü hazır gelsin
        for d in done:
            for name in SES[d]:
                for sub in ("wayland-sessions", "xsessions"):
                    p = "/usr/share/%s/%s" % (sub, name)
                    if os.path.exists(root + p):
                        os.makedirs(root + "/var/lib/sddm", exist_ok=True)
                        open(root + "/var/lib/sddm/state.conf", "w").write("[Last]\nSession=%s\nUser=%s\n" % (p, gs.value("username") or ""))
                        open(root + "/var/lib/jubatus/desktops.txt", "w").write("\n".join(x for x in sel if x not in done) + "\n")
                        return None
        if done:
            open(root + "/var/lib/jubatus/desktops.txt", "w").write("\n".join(x for x in sel if x not in done) + "\n")
    except Exception as e:
        libcalamares.utils.warning("jubatus_desktops_install: %s" % e)
    return None
