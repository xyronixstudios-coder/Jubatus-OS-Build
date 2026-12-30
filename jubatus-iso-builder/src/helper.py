#!/usr/bin/python3
# İlk açılış sihirbazının root yardımcısı. Ağ/depo hataları KURULUMU DURDURMAZ; uyarı olarak günlüğe yazılır.
import sys, json, glob, subprocess as s, pathlib, os
APPS={"vlc","gimp","libreoffice","obs-studio","inkscape","kdenlive","telegram-desktop"}
c=json.loads(sys.argv[1]); os.environ["DEBIAN_FRONTEND"]="noninteractive"
warn=[]
def run(*a):
    print(">",*a,flush=True)
    rc=s.run(a).returncode
    if rc: warn.append(" ".join(a[:3])); print("UYARI: komut basarisiz (kod %d), devam ediliyor"%rc,flush=True)
    return rc
wall="Jubatus-Default-Wallpaper.png" if c["theme"] in (2,9) else "Jubatus-Glass.png"
run("cp","/usr/share/backgrounds/jubatus/"+wall,"/var/lib/jubatus/wallpaper.png")
opt=pathlib.Path("/opt/jubatus/optional.txt"); opt=opt.read_text().split() if opt.exists() else []
drop=[p for p in opt if p not in c["debs"]]
def removes_desktop(pk):
    out=s.run(["apt-get","-s","purge",*pk],capture_output=True,text=True).stdout
    return any(l.split()[:1] in (["Remv"],["Purg"]) and l.split()[1].startswith(("nisora","wayfire","sddm")) for l in out.splitlines())
for p in drop:
    if removes_desktop([p]): print("UYARI: %s masaustunu de silecegi icin korundu"%p,flush=True)
    else: run("apt-get","purge","-y",p)
if c["online"]:
    run("apt-get","update","-o","Acquire::Retries=3")
    run("apt-get","-y","upgrade")
    pick=[a for a in c["apps"] if a in APPS]
    if pick: run("apt-get","install","-y",*pick)
X="xyronix-ai"
if X in c["debs"] and s.run(["dpkg","-s",X],capture_output=True).returncode!=0:
    try:
        ex=glob.glob("/opt/jubatus/extra/xyronix-ai_*.deb")
        if not ex and pathlib.Path("/opt/jubatus/online.json").exists() and c["online"]:
            import urllib.request, hashlib; j=json.load(open("/opt/jubatus/online.json")); f="/var/tmp/xyronix-ai.deb"
            urllib.request.urlretrieve(j["url"],f)
            if hashlib.file_digest(open(f,"rb"),"sha256").hexdigest()!=j["sha256"]: raise RuntimeError("sha256 uyusmuyor")
            ex=[f]
        if ex:
            if run("apt-get","install","-y",ex[0])==0:
                for f in glob.glob("/opt/jubatus/extra/*.deb")+["/var/tmp/xyronix-ai.deb"]: pathlib.Path(f).unlink(missing_ok=True)
    except Exception as e: warn.append("xyronix-ai: %s"%e); print("UYARI: xyronix-ai kurulamadi:",e,flush=True)
if {"jubatus-security","jubatus-recovery-interop-protocol"}&set(c["debs"]):
    pathlib.Path("/var/lib/jubatus/harden-pending").touch(); print("Güvenlik sertleştirmesi uygulanıyor, uzun sürebilir. Bilgisayarı kapatmayın. / Applying security hardening, this can take a long time. Do not power off.",flush=True); run("systemctl","start","jubatus-harden.service")
print("Tamamlandi."+(" Uyarilar: "+"; ".join(warn) if warn else ""),flush=True)
sys.exit(0)
