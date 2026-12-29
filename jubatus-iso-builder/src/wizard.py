#!/usr/bin/python3
import os, sys, json, glob, shutil, subprocess as s, pathlib
from PyQt6.QtCore import *
from PyQt6.QtGui import *
from PyQt6.QtWidgets import *
LANGS=["de","fr","es","ru","it","pt"]
L=os.environ.get("JUBATUS_LANG") or QLocale.system().name()[:2]
if L not in LANGS+["tr","en"]: L="en"
TR=L=="tr"
D={r[0]:r[1:] for r in (x.split("|") for x in """Back|Zurück|Retour|Atrás|Назад|Indietro|Voltar
Skip for now|Vorerst überspringen|Ignorer pour l’instant|Omitir por ahora|Пропустить|Salta per ora|Ignorar por agora
Continue|Weiter|Continuer|Continuar|Продолжить|Continua|Continuar
Restart|Neu starten|Redémarrer|Reiniciar|Перезагрузить|Riavvia|Reiniciar
Install|Installieren|Installer|Instalar|Установить|Installa|Instalar
Custom|Eigene|Personnalisé|Personalizado|Свой|Personalizzato|Personalizado
Pick your theme|Wähle dein Design|Choisis ton thème|Elige tu tema|Выберите тему|Scegli il tema|Escolhe o tema
Pick your panel|Wähle deine Leiste|Choisis ton panneau|Elige tu panel|Выберите панель|Scegli il pannello|Escolhe o painel
Get online|Mit dem Internet verbinden|Connexion à Internet|Conéctate a Internet|Подключение к интернету|Connettiti a Internet|Liga-te à Internet
Wi-Fi password|WLAN-Passwort|Mot de passe Wi-Fi|Contraseña Wi-Fi|Пароль Wi-Fi|Password Wi-Fi|Palavra-passe Wi-Fi
Connect|Verbinden|Se connecter|Conectar|Подключить|Connetti|Ligar
Connected|Verbunden|Connecté|Conectado|Подключено|Connesso|Ligado
Couldn’t connect. Check the password.|Verbindung fehlgeschlagen. Passwort prüfen.|Échec. Vérifie le mot de passe.|No se pudo conectar. Revisa la contraseña.|Не удалось. Проверьте пароль.|Connessione fallita. Controlla la password.|Falhou. Verifica a palavra-passe.
Which apps do you want?|Welche Apps möchtest du?|Quelles applications veux-tu ?|¿Qué aplicaciones quieres?|Какие приложения нужны?|Quali app vuoi?|Que aplicações queres?
Jubatus apps|Jubatus-Apps|Applications Jubatus|Aplicaciones Jubatus|Приложения Jubatus|App Jubatus|Aplicações Jubatus
Updates and setup|Updates und Einrichtung|Mises à jour et configuration|Actualizaciones y configuración|Обновления и настройка|Aggiornamenti e configurazione|Atualizações e configuração
You’re all set|Alles bereit|Tout est prêt|Todo listo|Всё готово|È tutto pronto|Está tudo pronto
Xyronix Studios wishes you a great time.|Xyronix Studios wünscht viel Spaß.|Xyronix Studios te souhaite un bon moment.|Xyronix Studios te desea que lo disfrutes.|Xyronix Studios желает приятной работы.|Xyronix Studios ti augura buon divertimento.|A Xyronix Studios deseja-te bom proveito.
Setup failed. Try again.|Einrichtung fehlgeschlagen. Erneut versuchen.|Échec. Réessaie.|Falló. Inténtalo de nuevo.|Ошибка. Повторите.|Operazione fallita. Riprova.|Falhou. Tenta de novo.""".splitlines())}
def T(tr,en): return tr if L=="tr" else D[en][LANGS.index(L)] if L in LANGS else en
HELLO=["Jubatus OS’e hoş geldin","Welcome to Jubatus OS","Willkommen bei Jubatus OS","Bienvenue sur Jubatus OS","Bienvenido a Jubatus OS","Добро пожаловать в Jubatus OS","Benvenuto in Jubatus OS","欢迎使用 Jubatus OS","Jubatus OS へようこそ","مرحبًا بك في Jubatus OS","Bem-vindo ao Jubatus OS"]
THEMES=["Nisora Dark","Nisora Light","Midnight Blue","Ocean","Forest","Sunset","Rose","Purple Night","Paper","High Contrast"]
PANELS=["Nisora","Windows","macOS","Ubuntu",T("Özel","Custom")]
APPS=["vlc","gimp","libreoffice","obs-studio","inkscape","kdenlive","telegram-desktop"]
QSS="""W{background:qlineargradient(x1:0,y1:0,x2:1,y2:1,stop:0 #24160a,stop:0.55 #14110f,stop:1 #0b0907)}
QWidget{background:transparent;color:#f7f1e8;font:15px 'Ubuntu'}
QLabel#h{font-size:36px;font-weight:700}
QProgressBar{background:#2a241f;border:0;border-radius:2px}
QProgressBar::chunk{background:qlineargradient(x1:0,y1:0,x2:1,y2:0,stop:0 #f2a93b,stop:1 #ff7a1a);border-radius:2px}
QPushButton{background:#2a241f;border:2px solid transparent;border-radius:12px;padding:12px 24px}
QPushButton:hover,QPushButton:focus{border-color:#f2a93b}
QPushButton:checked,QPushButton#go{background:#f2a93b;color:#1b1208;font-weight:700}
QListWidget,QLineEdit,QPlainTextEdit{background:#1f1a16;border:0;border-radius:12px;padding:8px}
QListWidget::item{padding:10px}"""
class W(QWidget):
    def __init__(s_):
        super().__init__(); s_.setWindowTitle("Jubatus"); s_.setAttribute(Qt.WidgetAttribute.WA_StyledBackground,True); s_.st=QStackedWidget(); s_.i=0
        v=QVBoxLayout(s_); v.setContentsMargins(64,40,64,32)
        s_.bar=QProgressBar(maximum=7,textVisible=False); s_.bar.setFixedHeight(4)
        v.addWidget(s_.bar); v.addWidget(s_.st,1); nav=QHBoxLayout(); v.addLayout(nav)
        s_.back=QPushButton(T("Geri dön","Back")); s_.skip=QPushButton(T("Şimdilik geç","Skip for now")); s_.go=QPushButton(T("Devam et","Continue")); s_.go.setObjectName("go")
        nav.addWidget(s_.back); nav.addStretch(); nav.addWidget(s_.skip); nav.addWidget(s_.go)
        s_.back.clicked.connect(lambda:s_.show_(s_.i-1)); s_.go.clicked.connect(s_.next_); s_.skip.clicked.connect(s_.skip_)
        # 1 hoş geldin
        p,l=s_.page("")
        logo=QLabel(alignment=Qt.AlignmentFlag.AlignCenter); logo.setPixmap(QPixmap("/opt/jubatus/logo.png").scaled(160,160,Qt.AspectRatioMode.KeepAspectRatio,Qt.TransformationMode.SmoothTransformation))
        s_.hello=QLabel(HELLO[{"tr":0,"en":1,"de":2,"fr":3,"es":4,"ru":5,"it":6,"pt":10}[L]],objectName="h",alignment=Qt.AlignmentFlag.AlignCenter)
        l.addStretch(); l.addWidget(logo); l.addWidget(s_.hello); l.addStretch(); s_.n=0
        row=QHBoxLayout(); row.addStretch()
        for c_,n_ in (("tr","Türkçe"),("en","English"),("de","Deutsch"),("fr","Français"),("es","Español"),("ru","Русский"),("it","Italiano"),("pt","Português")):
            b=QPushButton(n_,checkable=True); b.setChecked(c_==L); b.clicked.connect(lambda _,c=c_:s_.setlang(c)); row.addWidget(b)
        row.addStretch(); l.addLayout(row)
        s_.tm=QTimer(s_,timeout=s_.cycle); s_.tm.start(2400)
        s_.theme=s_.grid(T("Temanı seç","Pick your theme"),THEMES,2)
        s_.panel=s_.grid(T("Panel şeklini seç","Pick your panel"),PANELS)
        # 4 internet
        p,l=s_.page(T("İnternete bağlan","Get online")); s_.nets=QListWidget(); s_.pw=QLineEdit(echoMode=QLineEdit.EchoMode.Password,placeholderText=T("Wi-Fi parolası","Wi-Fi password"))
        b=QPushButton(T("Bağlan","Connect")); b.clicked.connect(s_.connect_); s_.msg=QLabel()
        for w in (s_.nets,s_.pw,b,s_.msg): l.addWidget(w)
        s_.apps=s_.checks(T("Hangi uygulamaları istersin?","Which apps do you want?"),APPS)
        names=open("/opt/jubatus/optional.txt").read().split()
        s_.debs=s_.checks(T("Jubatus uygulamaları","Jubatus apps"),names,True)
        if glob.glob("/opt/jubatus/extra/*.deb") or pathlib.Path("/opt/jubatus/online.json").exists():
            ic=glob.glob("/opt/jubatus/icons/xyronix-ai.*"); x=QListWidgetItem(QIcon(ic[0]) if ic else QIcon.fromTheme("xyronix-ai"),"xyronix-ai",s_.debs); x.setCheckState(Qt.CheckState.Unchecked)
        # 7 kurulum
        p,l=s_.page(T("Güncelleme ve kurulum","Updates and setup")); s_.log=QPlainTextEdit(readOnly=True); s_.busy=QProgressBar(); l.addWidget(s_.busy); l.addWidget(s_.log)
        p,l=s_.page(""); l.addStretch()
        for t,n in ((T("Artık hazırsın","You’re all set"),"h"),(T("Xyronix Studios keyifli kullanımlar diler.","Xyronix Studios wishes you a great time."),"")):
            l.addWidget(QLabel(t,objectName=n,alignment=Qt.AlignmentFlag.AlignCenter))
        l.addStretch(); s_.show_(0)
    def setlang(s_,c):
        if c!=L: os.environ["JUBATUS_LANG"]=c; os.environ["JUBATUS_NOINTRO"]="1"; os.execv(sys.executable,[sys.executable]+sys.argv)
    def paintEvent(s_,e):
        p=QPainter(s_); g=QLinearGradient(0,0,s_.width(),s_.height())
        g.setColorAt(0,QColor("#2a1a0b")); g.setColorAt(0.55,QColor("#14110f")); g.setColorAt(1,QColor("#0b0907")); p.fillRect(s_.rect(),g)
    def page(s_,title):
        p=QWidget(); l=QVBoxLayout(p); l.setSpacing(14)
        if title: l.addWidget(QLabel(title,objectName="h"))
        s_.st.addWidget(p); return p,l
    def grid(s_,title,items,d=1):
        p,l=s_.page(title); g=QGridLayout(); group=QButtonGroup(p)
        for k,n in enumerate(items):
            b=QPushButton(n,checkable=True); b.setMinimumHeight(72); group.addButton(b,k+1); g.addWidget(b,k//3 if len(items)<10 else k//2,k%3 if len(items)<10 else k%2)
        group.button(d).setChecked(True); l.addLayout(g); l.addStretch(); return group
    def checks(s_,title,names,on=False):
        p,l=s_.page(title); w=QListWidget(); w.setIconSize(QSize(36,36)); l.addWidget(w)
        for n in names:
            f=glob.glob(f"/opt/jubatus/icons/{n}.*"); it=QListWidgetItem(QIcon(f[0]) if f else QIcon.fromTheme(n),n,w); it.setCheckState(Qt.CheckState.Checked if on else Qt.CheckState.Unchecked)
        return w
    def ticked(s_,w): return [w.item(k).text() for k in range(w.count()) if w.item(k).checkState()==Qt.CheckState.Checked]
    def fade(s_,w,ms=420):
        e=QGraphicsOpacityEffect(w); w.setGraphicsEffect(e); a=QPropertyAnimation(e,b"opacity",w); a.setDuration(ms); a.setStartValue(0.0); a.setEndValue(1.0)
        a.finished.connect(lambda:w.setGraphicsEffect(None)); a.start()
    def cycle(s_):
        if s_.i==0: s_.n=(s_.n+1)%len(HELLO); s_.hello.setText(HELLO[s_.n]); s_.fade(s_.hello,700)
    def show_(s_,i):
        s_.i=i; s_.st.setCurrentIndex(i); s_.bar.setValue(i); w=s_.st.currentWidget(); s_.fade(w)
        a=QPropertyAnimation(w,b"pos",w); a.setDuration(420); a.setStartValue(w.pos()+QPoint(48,0)); a.setEndValue(w.pos()); a.setEasingCurve(QEasingCurve.Type.OutCubic); a.start()
        s_.back.setVisible(0<i<7); s_.skip.setVisible(0<i<6); s_.go.setEnabled(True)
        s_.go.setText(T("Yeniden başlat","Restart") if i==7 else T("Kur","Install") if i==6 else T("Devam et","Continue"))
        if i==3:
            s_.nets.clear(); r=s.run(["nmcli","-t","-f","SSID","dev","wifi"],capture_output=True,text=True)
            s_.nets.addItems(sorted(set(filter(None,r.stdout.splitlines()))))
    def connect_(s_):
        it=s_.nets.currentItem()
        if not it: return
        a=["nmcli","dev","wifi","connect",it.text()]+(["password",s_.pw.text()] if s_.pw.text() else [])
        r=s.run(a,capture_output=True,text=True,timeout=60); s_.msg.setText(T("Bağlandı","Connected") if r.returncode==0 else T("Bağlanamadı, parolayı kontrol et.","Couldn’t connect. Check the password."))
    def skip_(s_):
        if s_.i in (1,2): (s_.theme if s_.i==1 else s_.panel).button(2 if s_.i==1 else 1).setChecked(True)
        if s_.i in (4,5):
            w=s_.apps if s_.i==4 else s_.debs
            for k in range(w.count()): w.item(k).setCheckState(Qt.CheckState.Unchecked if (s_.i==4 or w.item(k).text()=="xyronix-ai") else Qt.CheckState.Checked)
        s_.show_(s_.i+1)
    def next_(s_):
        if s_.i==7:
            f=pathlib.Path.home()/".config/jubatus"; f.mkdir(parents=True,exist_ok=True); (f/"done").touch(); os.sync()
            # Nisora yeni ayarlarla sifirdan acilsin
            if s.run(["systemctl","reboot"]).returncode!=0: s.run(["loginctl","terminate-session",os.environ.get("XDG_SESSION_ID","self")])
            s_.close()
        elif s_.i==6: s_.install()
        else: s_.show_(s_.i+1)
    def install(s_):
        for b in (s_.go,s_.back): b.setEnabled(False)
        s_.busy.setRange(0,0)
        inp=f"{dict(tr=2,en=3,de=4,fr=5,es=6,ru=7,it=8,pt=9)[L]}\n{s_.theme.checkedId()}\n1\n{s_.panel.checkedId()}\n1\n1\n1\n1\n1\n1\n"
        cfg=pathlib.Path.home()/".config/nisora"; bak=pathlib.Path.home()/".cache/jubatus/nisora-config.bak"
        if cfg.is_dir(): shutil.rmtree(bak,ignore_errors=True); shutil.copytree(cfg,bak,symlinks=True)
        r=s.run(["jubatus-pty-answer",",".join(inp.split()),"--","nisora-setup"],text=True,capture_output=True); lg=pathlib.Path.home()/".cache/jubatus"; lg.mkdir(parents=True,exist_ok=True); (lg/"nisora-setup.log").write_text(r.stdout+r.stderr); s_.log.appendPlainText(r.stdout[-400:])
        if r.returncode!=0 and bak.is_dir(): shutil.copytree(bak,cfg,symlinks=True,dirs_exist_ok=True)  # yarim ayar kalmasin
        s.run(["jubatus-theme-sync","light" if s_.theme.checkedId() in (2,9) else "dark"])
        online=s.run(["nm-online","-q","-t","5"]).returncode==0
        c=dict(theme=s_.theme.checkedId(),apps=s_.ticked(s_.apps),debs=s_.ticked(s_.debs),online=online)
        q=s_.proc=QProcess(s_); q.setProcessChannelMode(QProcess.ProcessChannelMode.MergedChannels)
        q.readyRead.connect(lambda:s_.log.appendPlainText(bytes(q.readAll()).decode(errors="replace")))
        q.finished.connect(s_.done_); q.start("pkexec",["/usr/local/bin/jubatus-helper",json.dumps(c)])
    def done_(s_,code,_):
        s_.busy.setRange(0,1); s_.busy.setValue(int(code==0))
        if code==0: s_.show_(7)
        else: s_.log.appendPlainText(T("Kurulum tamamlanamadı. Tekrar dene.","Setup failed. Try again.")); s_.go.setEnabled(True); s_.back.setEnabled(True)
import math
class Intro(QWidget):
    def __init__(s_):
        super().__init__(); s_.t=0.0; s_.px=QPixmap("/opt/jubatus/logo.png"); s_.done=lambda:None
        s_.tm=QTimer(s_,interval=16,timeout=s_.step); s_.tm.start()
    def step(s_):
        s_.t+=0.016; s_.update()
        if s_.t>5.2: s_.tm.stop(); s_.done()
    def paintEvent(s_,e):
        p=QPainter(s_); p.setRenderHint(QPainter.RenderHint.Antialiasing); p.fillRect(s_.rect(),QColor("#0d0b09"))
        t=s_.t; E=lambda u:u*u*(3-2*u); C=lambda x:max(0.0,min(1.0,x))
        m=E(C((t-1.8)/1.4)); fade=1-E(C((t-3.0)/0.8)); lg=E(C((t-3.0)/1.5)); R=min(s_.width(),s_.height())*0.16
        p.translate(s_.rect().center())
        if fade>0:
            pen=QPen(QColor(242,169,59,int(255*fade)),5); pen.setCapStyle(Qt.PenCapStyle.RoundCap); p.setPen(pen)
            for i in range(32):
                a=i*2*math.pi/32+t*(1.4-0.9*m); r=R*(0.45+0.9*abs(math.sin(t*2.2+i*0.5)))*(1-m)+R*m
                x,y=r*math.cos(a),r*math.sin(a); L=R*0.35*(1-m)+R*0.2*m
                dx=(1-m)*math.cos(a)-m*math.sin(a); dy=(1-m)*math.sin(a)+m*math.cos(a)
                p.drawLine(QPointF(x,y),QPointF(x+dx*L,y+dy*L))
        if lg>0:
            p.setOpacity(lg); p.rotate(-360*(1-lg)); sz=R*2.2*(0.3+0.7*lg)
            p.drawPixmap(QRectF(-sz/2,-sz/2,sz,sz),s_.px,QRectF(s_.px.rect()))
class Glow(QWidget):
    def __init__(s_,par):
        super().__init__(par); s_.setAttribute(Qt.WidgetAttribute.WA_TransparentForMouseEvents); s_.a=0
        QTimer(s_,interval=30,timeout=s_.tick).start()
    def tick(s_):
        s_.a=(s_.a+2)%360; s_.resize(s_.parent().size()); s_.raise_(); s_.update()
    def paintEvent(s_,e):
        if s_.parent().i!=7: return
        p=QPainter(s_); p.setRenderHint(QPainter.RenderHint.Antialiasing); g=QConicalGradient(QPointF(s_.rect().center()),s_.a)
        g.setColorAt(0,QColor(242,169,59,230)); g.setColorAt(0.35,QColor(242,169,59,0)); g.setColorAt(0.7,QColor(255,120,30,170)); g.setColorAt(1,QColor(242,169,59,230))
        p.setPen(QPen(QBrush(g),10)); p.drawRoundedRect(QRectF(s_.rect()).adjusted(6,6,-6,-6),18,18)
app=QApplication(sys.argv); app.setStyleSheet(QSS); w=W(); Glow(w); it=Intro()
def go(): it.close(); w.showFullScreen()
it.done=go
if os.environ.get("JUBATUS_NOINTRO"): go()
else: it.showFullScreen()
sys.exit(app.exec())
