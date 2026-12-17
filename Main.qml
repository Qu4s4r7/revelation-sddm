import "."
import QtQuick
import QtQuick.Effects
import "components"

Item {
    id: root
    width: 1920
    height: 1080

    property bool capsLockOn: false
    property bool virtualKeyboardVisible: !Config.virtualKeyboardStartHidden

    function toggleKeyboard() {
        virtualKeyboardVisible = !virtualKeyboardVisible;
        if (virtualKeyboardVisible && loginScreen) {
            loginScreen.resetFocus();
        }
    }

    Component.onCompleted: {
        if (typeof keyboard !== "undefined" && keyboard) {
            capsLockOn = Boolean(keyboard.capsLock);
        }
    }

    onCapsLockOnChanged: {
        loginScreen.updateCapsLock();
    }

    Image {
        id: backgroundImage
        anchors.fill: parent
        source: Config.getBackground(Config.loginScreenBackground)
        fillMode: {
            if (Config.backgroundFillMode === "stretch") return Image.Stretch;
            if (Config.backgroundFillMode === "fit") return Image.PreserveAspectFit;
            return Image.PreserveAspectCrop;
        }
        smooth: true
        mipmap: true
    }

    // Ajuste de brillo/saturación global (sin blur en toda la pantalla)
    MultiEffect {
        id: backgroundEffect
        source: backgroundImage
        anchors.fill: parent
        visible: Config.loginScreenBrightness !== 0.0 || Config.loginScreenSaturation !== 0.0
        blurEnabled: false
        brightness: Config.loginScreenBrightness
        saturation: Config.loginScreenSaturation
        autoPaddingEnabled: false
    }

    // Capa sutil de oscurecimiento del fondo
    Rectangle {
        id: backgroundDimLayer
        anchors.fill: parent
        color: "#2E000000"
    }

    // Esquina superior derecha discreta
    TopBar {
        id: topBar
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 0
        anchors.rightMargin: 10
        virtualKeyboardOpen: root.virtualKeyboardVisible
        sessionIndex: (typeof sessionModel !== "undefined" && sessionModel && typeof sessionModel.lastIndex === "number" && sessionModel.lastIndex >= 0)
                      ? sessionModel.lastIndex : 0
        onSessionChanged: (newIdx) => {
            if (loginScreen) {
                loginScreen.sessionIndex = newIdx;
            }
        }
        onToggleVirtualKeyboard: root.toggleKeyboard()
    }

    // Reloj estilo macOS arriba al centro
    Column {
        id: clockBlock
        anchors.top: parent.top
        anchors.topMargin: 80
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 0

        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            color: '#ffffff'
            font.family: "SF Pro Display, Inter, Noto Sans, sans-serif"
            font.pixelSize: 22
            font.weight: 400
            text: Qt.formatDate(new Date(), "ddd d 'de' MMM")
        }

        Text {
            id: timeText
            anchors.horizontalCenter: parent.horizontalCenter
            color: '#b9ffffff'
            font.family: "SF Pro Display, Inter, Noto Sans, sans-serif"
            font.pixelSize: 116
            font.weight: Font.Bold
            text: Qt.formatTime(new Date(), "h:mm")
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: {
                dateText.text = Qt.formatDate(new Date(), "ddd d 'de' MMM");
                timeText.text = Qt.formatTime(new Date(), "h:mm");
            }
        }
    }

    // Bloque de login inferior
    LoginScreen {
        id: loginScreen
        anchors.fill: parent
        backgroundSource: backgroundImage
        sessionIndex: topBar.sessionIndex
        showKeyboard: root.virtualKeyboardVisible
    }

    // Teclado virtual flotante
    Loader {
        id: virtualKeyboardLoader
        anchors.fill: parent
        z: 50
        active: root.virtualKeyboardVisible || item !== null
        source: "components/VirtualKeyboard.qml"
        onLoaded: {
            if (item) {
                item.activated = root.virtualKeyboardVisible;
            }
        }
    }

    Connections {
        target: root
        function onVirtualKeyboardVisibleChanged() {
            if (virtualKeyboardLoader.item) {
                virtualKeyboardLoader.item.activated = root.virtualKeyboardVisible;
            }
        }
    }
}