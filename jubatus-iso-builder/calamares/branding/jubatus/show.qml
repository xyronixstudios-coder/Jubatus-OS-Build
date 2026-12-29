import QtQuick 2.0
import calamares.slideshow 1.0
Presentation {
  id: p
  property var tx: ({
    tr: "Jubatus OS bilgisayarınıza kuruluyor.\nLütfen bekleyiniz.",
    de: "Jubatus OS wird installiert.\nBitte warten.",
    fr: "Jubatus OS s’installe sur votre ordinateur.\nVeuillez patienter.",
    es: "Jubatus OS se está instalando.\nPor favor, espere.",
    ru: "Jubatus OS устанавливается.\nПожалуйста, подождите.",
    it: "Jubatus OS è in fase di installazione.\nAttendere prego.",
    pt: "O Jubatus OS está a ser instalado.\nAguarde." })
  property string msg: tx[Qt.locale().name.substring(0, 2)] || "Jubatus OS is being installed on your computer.\nPlease wait."
  Timer { interval: 7000; running: true; repeat: true; onTriggered: p.goToNextSlide() }
  Slide { Card { src: "s1.jpg"; msg: p.msg } }
  Slide { Card { src: "s2.jpg"; msg: p.msg } }
  Slide { Card { src: "s3.jpg"; msg: p.msg } }
  Slide { Card { src: "s4.jpg"; msg: p.msg } }
}
