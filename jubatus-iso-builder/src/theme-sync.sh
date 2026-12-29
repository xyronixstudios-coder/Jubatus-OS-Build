#!/bin/sh
# Kullanım: jubatus-theme-sync dark|light  (kullanıcı oturumunda). GTK, Qt/KDE uygulamaları, Firefox ve imleç aynı temaya geçer.
m=${1:-light}
if [ "$m" = dark ]; then CS=prefer-dark; GT=Adwaita-dark; CUR=Breeze_Light; PREF=1; KS=BreezeDark; IC=breeze-dark; else CS=default; GT=Adwaita; CUR=breeze_cursors; PREF=0; KS=BreezeLight; IC=breeze; fi
gs() { gsettings set org.gnome.desktop.interface "$@" 2>/dev/null; }
gs color-scheme "$CS"; gs gtk-theme "$GT"; gs cursor-theme "$CUR"; gs icon-theme "$IC"
gsettings set org.gnome.desktop.wm.preferences button-layout 'appmenu:minimize,maximize,close' 2>/dev/null
mkdir -p ~/.config/gtk-3.0 ~/.config/gtk-4.0
printf '[Settings]\ngtk-application-prefer-dark-theme=%s\ngtk-theme-name=%s\ngtk-cursor-theme-name=%s\ngtk-decoration-layout=appmenu:minimize,maximize,close\n' "$PREF" "$GT" "$CUR" > ~/.config/gtk-3.0/settings.ini
cp ~/.config/gtk-3.0/settings.ini ~/.config/gtk-4.0/settings.ini
# KDE/Qt uygulamalari renkleri kdeglobals'tan okur
python3 - "$KS" "$IC" <<'P'
import configparser, pathlib, subprocess, sys
scheme, icons = sys.argv[1:3]
def ini():
    c = configparser.ConfigParser(interpolation=None, delimiters=("=",), strict=False); c.optionxform = str; return c
f = pathlib.Path.home() / ".config/kdeglobals"; g = ini(); g.read(f)
s = ini(); s.read("/usr/share/color-schemes/%s.colors" % scheme)
for sec in s.sections():
    if sec.startswith(("Colors:", "ColorEffects:", "WM")): g[sec] = dict(s[sec])
for sec, key, val in (("General", "ColorScheme", scheme), ("KDE", "widgetStyle", "Breeze"), ("Icons", "Theme", icons)):
    if not g.has_section(sec): g.add_section(sec)
    g[sec][key] = val
with f.open("w") as out: g.write(out, space_around_delimiters=False)
# acik KDE uygulamalari da aninda yenilensin (0 = renk paleti)
subprocess.run(["dbus-send", "--session", "--type=signal", "/KGlobalSettings", "org.kde.KGlobalSettings.notifyChange", "int32:0", "int32:0"], stderr=subprocess.DEVNULL)
P
f=~/.config/nisora/wayfire.ini
if [ -f "$f" ]; then
  if grep -q '^cursor_theme' "$f"; then sed -i "s/^cursor_theme.*/cursor_theme = $CUR/" "$f"
  elif grep -q '^\[input\]' "$f"; then sed -i "/^\[input\]/a cursor_theme = $CUR" "$f"
  else printf '\n[input]\ncursor_theme = %s\n' "$CUR" >> "$f"; fi
fi
exit 0
