import QtQuick
import QtQuick.Controls
import "../"

Row {
    id: topBar

    readonly property int safeLastSession: (typeof sessionModel !== "undefined" && sessionModel && sessionModel.lastIndex >= 0)
                                           ? sessionModel.lastIndex : 0
    property int sessionIndex: safeLastSession
    property bool virtualKeyboardOpen: false

    signal sessionChanged(int newIndex)
    signal toggleVirtualKeyboard()

    spacing: 6

    // Selector de entorno / sesión (único elemento con texto visible)
    ComboBox {
        id: sessionBox
        model: (typeof sessionModel !== "undefined") ? sessionModel : null
        textRole: "name"
        currentIndex: topBar.sessionIndex
        anchors.verticalCenter: parent.verticalCenter
        onCurrentIndexChanged: {
            if (currentIndex >= 0) {
                topBar.sessionIndex = currentIndex;
                topBar.sessionChanged(currentIndex);
            }
        }
        implicitWidth: Math.max(96, contentText.implicitWidth + 20)
        height: 24

        background: Rectangle {
            radius: 6
            color: "#22000000"
            border.color: "#33FFFFFF"
            border.width: 1
        }

        contentItem: Text {
            id: contentText
            leftPadding: 8
            rightPadding: 12
            text: sessionBox.displayText || "Español"
            color: "#F2FFFFFF"
            font.family: "SF Pro Display, Inter, Noto Sans, sans-serif"
            font.pixelSize: 12
            font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }

    // Ícono de teclado virtual (sin texto)
    IconButton {
        icon: Config.getIcon("keyboard")
        showLabel: false
        iconSize: 18
        backgroundColor: topBar.virtualKeyboardOpen ? "#38FFFFFF" : "transparent"
        activeBackgroundColor: "#26FFFFFF"
        borderSize: 0
        borderRadius: 6
        anchors.verticalCenter: parent.verticalCenter
        onClicked: topBar.toggleVirtualKeyboard()
    }

    // Suspender
    IconButton {
        icon: Config.getIcon("sleep")
        showLabel: false
        iconSize: 18
        backgroundColor: "transparent"
        activeBackgroundColor: "#26FFFFFF"
        borderSize: 0
        borderRadius: 6
        anchors.verticalCenter: parent.verticalCenter
        onClicked: {
            if (typeof sddm !== "undefined" && typeof sddm.suspend === "function") {
                sddm.suspend();
            }
        }
    }

    // Hibernar
    IconButton {
        icon: Config.getIcon("hibernate")
        showLabel: false
        iconSize: 18
        backgroundColor: "transparent"
        activeBackgroundColor: "#26FFFFFF"
        borderSize: 0
        borderRadius: 6
        anchors.verticalCenter: parent.verticalCenter
        onClicked: {
            if (typeof sddm !== "undefined" && typeof sddm.hibernate === "function") {
                sddm.hibernate();
            } else if (typeof sddm !== "undefined" && typeof sddm.suspend === "function") {
                sddm.suspend();
            }
        }
    }

    // Ícono de reiniciar (sin texto)
    IconButton {
        icon: Config.getIcon("restart")
        showLabel: false
        iconSize: 18
        backgroundColor: "transparent"
        activeBackgroundColor: "#26FFFFFF"
        borderSize: 0
        borderRadius: 6
        anchors.verticalCenter: parent.verticalCenter
        onClicked: sddm.reboot()
    }

    // Ícono de apagar (sin texto)
    IconButton {
        icon: Config.getIcon("power")
        showLabel: false
        iconSize: 18
        backgroundColor: "transparent"
        activeBackgroundColor: "#26FFFFFF"
        borderSize: 0
        borderRadius: 6
        anchors.verticalCenter: parent.verticalCenter
        onClicked: sddm.powerOff()
    }
}