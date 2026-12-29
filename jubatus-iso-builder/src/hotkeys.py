#!/usr/bin/python3
# Nisora'nın wayfire.ini dosyasına eksik kısayolları ekler. Parlaklık tuşlarında var olan komutu da
# Jubatus'unkiyle değiştirir (çalışmayan komut kalmasın). Birden çok çalıştırılabilir.
import pathlib, re, sys, time
MARK = "# jubatus-hotkeys-v2"
# (ad, tuş, komut, basılı tutunca yinelensin mi, var olanı ez)
CMD = [("brightup","KEY_BRIGHTNESSUP","jubatus-key brightup",True,True),("brightdown","KEY_BRIGHTNESSDOWN","jubatus-key brightdown",True,True),
 ("volup","KEY_VOLUMEUP","jubatus-key volup",True,False),("voldown","KEY_VOLUMEDOWN","jubatus-key voldown",True,False),("mute","KEY_MUTE","jubatus-key mute",False,False),
 ("micmute","KEY_MICMUTE","jubatus-key mic",False,False),("rfkill","KEY_RFKILL","jubatus-key rfkill",False,False),("wlan","KEY_WLAN","jubatus-key rfkill",False,False),
 ("play","KEY_PLAYPAUSE","playerctl play-pause",False,False),("next","KEY_NEXTSONG","playerctl next",False,False),("prev","KEY_PREVIOUSSONG","playerctl previous",False,False),
 ("stopcd","KEY_STOPCD","playerctl stop",False,False),("kbdup","KEY_KBDILLUMUP","jubatus-key kbdup",False,False),("kbddown","KEY_KBDILLUMDOWN","jubatus-key kbddown",False,False),
 ("kbdtog","KEY_KBDILLUMTOGGLE","jubatus-key kbdtoggle",False,False),("lockkey","KEY_SCREENLOCK","nisora-ctl lock",False,False),("sleepkey","KEY_SLEEP","jubatus-key sleep",False,False),
 ("printkey","KEY_PRINT","x-shot",False,False)]

def add(t, sec, lines):
    m = re.search(r'^\[%s\][ \t]*$' % re.escape(sec), t, re.M)
    if m: return t[:m.end()] + "\n" + "\n".join(lines) + t[m.end():]
    return t.rstrip("\n") + "\n\n[%s]\n" % sec + "\n".join(lines) + "\n"

def patch(txt):
    new = []
    for n, key, cmd, rep, force in CMD:
        b = re.search(r'^((?:repeatable_)?binding)_(\w+)[ \t]*=[ \t]*%s\b.*$' % key, txt, re.M)
        if b:
            if force:
                txt, c = re.subn(r'^command_%s[ \t]*=.*$' % re.escape(b[2]), "command_%s = %s" % (b[2], cmd), txt, flags=re.M)
                if not c: new.append("command_%s = %s" % (b[2], cmd))
            continue
        if re.search(r'^\w*binding_%s\b' % n, txt, re.M): n = "jubatus_" + n
        new += ["%sbinding_%s = %s" % ("repeatable_" if rep else "", n, key), "command_%s = %s" % (n, cmd)]
    if new: txt = add(txt, "command", new)
    # "command" eklentisi etkin olmalı (plugins satırı ters bölüyle alt satırlara taşabilir)
    m = re.search(r'^plugins[ \t]*=((?:.*\\\n)*.*)$', txt, re.M)
    if m and "command" not in m[1].replace("\\", " ").split():
        txt = txt[:m.start(1)] + " command" + txt[m.start(1):]
    if not re.search(r'^next_view[ \t]*=', txt, re.M):
        txt = add(txt, "switcher", ["next_view = <alt> KEY_TAB", "prev_view = <alt> <shift> KEY_TAB"])
    return txt.rstrip("\n") + "\n" + MARK + "\n"

if __name__ == "__main__":
    f = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path.home() / ".config/nisora/wayfire.ini"
    for _ in range(120):
        if f.exists() and f.stat().st_size: break
        time.sleep(1)
    else: sys.exit(0)
    t = f.read_text()
    if MARK not in t: f.write_text(patch(t))
