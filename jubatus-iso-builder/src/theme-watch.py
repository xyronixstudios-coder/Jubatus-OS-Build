#!/usr/bin/python3
# Nisora'nın config.json dosyasındaki "mode" değişince GTK/Qt/Firefox/imleç ve (Jubatus'un kendi) duvar kağıdını eşitler.
import json, os, pathlib, subprocess, time
cfg = pathlib.Path.home() / ".config/nisora/config.json"
DARK = "/usr/share/backgrounds/jubatus/Jubatus-Glass.png"; LIGHT = "/usr/share/backgrounds/jubatus/Jubatus-Default-Wallpaper.png"
OWN = {DARK, LIGHT, "/var/lib/jubatus/wallpaper.png"}
last = None; mt = None
LOG = pathlib.Path.home() / ".cache/jubatus/theme-watch.log"; LOG.parent.mkdir(parents=True, exist_ok=True)
def log(m):
    with LOG.open("a") as f: f.write(time.strftime("%F %T ") + m + "\n")
while True:
    try:
        m = cfg.stat().st_mtime
        if m != mt:
            mt = m; d = json.loads(cfg.read_text()); mode = d.get("mode")
            if mode not in ("dark", "light") and d.get("themeName"):
                mode = "light" if any(w in str(d["themeName"]) for w in ("Light", "Paper")) else "dark"
            if mode in ("dark", "light") and mode != last:
                first = last is None; last = mode
                rc = subprocess.run(["jubatus-theme-sync", mode]).returncode; log("mode=%s sync=%s" % (mode, rc))
                wp = d.get("wallpaper", ""); want = DARK if mode == "dark" else LIGHT
                if not first and wp != want and (wp in OWN or "/nisora/wallpapers/" in wp):
                    d["wallpaper"] = want; cfg.write_text(json.dumps(d, indent=1, ensure_ascii=False)); mt = cfg.stat().st_mtime
    except (OSError, ValueError):
        pass
    time.sleep(float(os.environ.get("JUBATUS_WATCH_SEC", "2")))
