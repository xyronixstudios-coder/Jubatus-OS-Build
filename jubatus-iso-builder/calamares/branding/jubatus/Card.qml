import QtQuick 2.0
Item {
  property string src
  property string msg
  anchors.fill: parent
  Rectangle { anchors.fill: parent; color: "#0d0b09" }
  Image { anchors.fill: parent; source: src; fillMode: Image.PreserveAspectCrop; smooth: true }
  Rectangle { anchors.fill: parent; gradient: Gradient {
    GradientStop { position: 0.45; color: "#00000000" }
    GradientStop { position: 1.0; color: "#e60d0b09" } } }
  Column { anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 44; spacing: 12
    Image { source: "logo.png"; width: 60; height: 60; smooth: true }
    Text { text: msg; color: "#f7f1e8"; font.pixelSize: 28; font.bold: true }
    Rectangle { width: 90; height: 4; radius: 2; color: "#f2a93b" } }
}
