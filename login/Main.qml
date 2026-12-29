import QtQuick 2.15

Rectangle {
    id: root
    width: 1280
    height: 800
    color: "#050a1c"
    property int idx: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property var now: new Date()

    Repeater {
        id: users
        model: userModel
        Item { property string uname: model.name }
        onItemAdded: root.show()
    }
    function show() {
        var it = users.itemAt(idx)
        nama.text = it ? it.uname : ""
        info.text = "Akun " + (idx + 1) + " dari " + users.count
    }
    function geser(n) {
        if (users.count < 1) return
        idx = (idx + n + users.count) % users.count
        pass.text = ""
        show()
        pass.forceActiveFocus()
    }
    function masuk() { sddm.login(nama.text, pass.text, sessionModel.lastIndex) }
    Component.onCompleted: { show(); pass.forceActiveFocus() }
    Connections {
        target: sddm
        function onLoginFailed() { pass.text = ""; info.text = "Password salah, coba lagi" }
    }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Image { anchors.fill: parent; source: "wallpaper.png"; fillMode: Image.PreserveAspectCrop }

    Item {
        width: 1280
        height: 800
        anchors.centerIn: parent
        scale: Math.min(root.width / 1280, root.height / 800)

        Text {
            y: 175; anchors.horizontalCenter: parent.horizontalCenter
            color: "white"; font.family: "Montserrat"; font.pixelSize: 17
            text: ["Minggu","Senin","Selasa","Rabu","Kamis","Jumat","Sabtu"][root.now.getDay()] + ", " + root.now.getDate() + " " +
                  ["Januari","Februari","Maret","April","Mei","Juni","Juli","Agustus","September","Oktober","November","Desember"][root.now.getMonth()] + " " + root.now.getFullYear()
        }
        Rectangle { x: 575; y: 208; width: 130; height: 1; color: "#aaffffff" }

        Repeater {
            model: [446, 537, 655, 747]
            Rectangle {
                x: modelData; y: 219; width: 86; height: 146; radius: 8
                color: "#22101c3c"; border.color: "#66b0c4ee"
                Text {
                    anchors.centerIn: parent
                    color: "white"; font.family: "Montserrat"; font.weight: Font.Light; font.pixelSize: 100
                    text: Qt.formatDateTime(root.now, "HHmm").charAt(index)
                }
            }
        }
        Text { x: 632; y: 252; text: ":"; color: "white"; font.family: "Montserrat"; font.weight: Font.Light; font.pixelSize: 60 }
        Text {
            y: 378; anchors.horizontalCenter: parent.horizontalCenter
            text: "WELCOME TO VISION OS"; color: "white"; font.family: "Montserrat"; font.pixelSize: 15; font.letterSpacing: 4
        }

        Rectangle {
            x: 455; y: 596; width: 330; height: 192; radius: 14; scale: 0.76; transformOrigin: Item.Bottom
            color: "#b30a1430"; border.color: "#33b0c4ee"

            Repeater {
                model: [-1, 1]
                Rectangle {
                    x: modelData < 0 ? 14 : 272; y: 14; width: 44; height: 44; radius: 8
                    color: area.containsMouse ? "#3a5aa0" : "#24396e"
                    Text { anchors.centerIn: parent; anchors.verticalCenterOffset: -3; text: modelData < 0 ? "‹" : "›"; color: "white"; font.pixelSize: 32 }
                    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: root.geser(modelData) }
                }
            }
            Rectangle {
                x: 66; y: 14; width: 198; height: 44; radius: 8
                color: "#66101c3c"; border.color: "#44b0c4ee"
                Text { id: nama; anchors.centerIn: parent; width: 186; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; color: "white"; font.pixelSize: 18; font.bold: true }
            }
            Rectangle {
                x: 14; y: 66; width: 302; height: 44; radius: 8
                color: "#66101c3c"; border.color: pass.activeFocus ? "#6f9bd8" : "#44b0c4ee"
                TextInput {
                    id: pass
                    anchors.fill: parent; anchors.margins: 12
                    color: "white"; font.pixelSize: 16; echoMode: TextInput.Password; clip: true
                    onAccepted: root.masuk()
                    Keys.onUpPressed: root.geser(-1)
                    Keys.onDownPressed: root.geser(1)
                }
                Text { x: 12; anchors.verticalCenter: parent.verticalCenter; visible: pass.text === ""; text: "Password"; color: "#8fa4cc"; font.pixelSize: 15 }
            }
            Rectangle {
                x: 14; y: 118; width: 302; height: 44; radius: 8
                color: go.containsMouse ? "#2f4f94" : "#213a70"
                Text { anchors.centerIn: parent; text: "Masuk"; color: "white"; font.pixelSize: 17 }
                MouseArea { id: go; anchors.fill: parent; hoverEnabled: true; onClicked: root.masuk() }
            }
            Text { id: info; y: 168; anchors.horizontalCenter: parent.horizontalCenter; color: "#a9c0ea"; font.pixelSize: 12 }
        }
    }
}
