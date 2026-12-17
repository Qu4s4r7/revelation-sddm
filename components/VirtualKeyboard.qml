import QtQuick
import QtQuick.Window
import QtQuick.VirtualKeyboard
import QtQuick.VirtualKeyboard.Settings
import "../"

InputPanel {
    id: inputPanel

    property bool activated: false
    property int bottomOffset: 36
    property bool vKeyboardMoved: false

    width: Math.min(
        (typeof loginScreen !== "undefined" && loginScreen && loginScreen.width) ? loginScreen.width * 0.55 : 800,
        720
    ) * Config.automaticScale(Screen.devicePixelRatio)

    active: activated && Qt.inputMethod.visible
    visible: activated && (typeof loginScreen === "undefined" || !loginScreen
             || (loginScreen.showKeyboard && loginScreen.state !== "selectingUser" && loginScreen.state !== "authenticating"))
    opacity: visible ? 1.0 : 0.0

    externalLanguageSwitchEnabled: true
    onExternalLanguageSwitch: {
        if (typeof loginScreen !== "undefined" && loginScreen && loginScreen.toggleLayoutPopup) {
            loginScreen.toggleLayoutPopup();
        }
    }

    Component.onCompleted: {
        VirtualKeyboardSettings.styleName = "revelation";
    }

    onVisibleChanged: {
        if (visible) {
            Qt.inputMethod.show();
            if (typeof loginScreen !== "undefined" && loginScreen && loginScreen.resetFocus) {
                loginScreen.resetFocus();
            }
        } else {
            Qt.inputMethod.hide();
        }
    }

    x: {
        if (vKeyboardMoved) {
            return x;
        }
        return parent ? (parent.width - inputPanel.width) / 2 : 0;
    }

    y: {
        if (vKeyboardMoved) {
            return y;
        }
        if (!parent) {
            return 0;
        }
        var marginBottom = (typeof Config !== "undefined" && typeof Config.loginAreaMargin === "number" && Config.loginAreaMargin >= 0)
                           ? Math.max(bottomOffset, Config.loginAreaMargin)
                           : bottomOffset;
        return parent.height - inputPanel.height - marginBottom;
    }

    Behavior on y {
        enabled: Config.enableAnimations && !inputPanel.vKeyboardMoved
        NumberAnimation {
            duration: 150
        }
    }

    Behavior on x {
        enabled: Config.enableAnimations && !inputPanel.vKeyboardMoved
        NumberAnimation {
            duration: 150
        }
    }

    Behavior on opacity {
        enabled: Config.enableAnimations
        NumberAnimation {
            duration: 250
        }
    }

    MouseArea {
        id: vKeyboardDragArea
        property point initialPosition: Qt.point(-1, -1)
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: (typeof loginScreen === "undefined" || !loginScreen || loginScreen.userNeedsPassword)
                     ? Qt.ArrowCursor : Qt.ForbiddenCursor
        drag.target: inputPanel
        acceptedButtons: Qt.MiddleButton
        onPressed: function (event) {
            cursorShape = Qt.ClosedHandCursor;
            initialPosition = Qt.point(event.x, event.y);
        }
        onReleased: function (event) {
            cursorShape = (typeof loginScreen === "undefined" || !loginScreen || loginScreen.userNeedsPassword)
                          ? Qt.ArrowCursor : Qt.ForbiddenCursor;
            if (initialPosition !== Qt.point(event.x, event.y) && !inputPanel.vKeyboardMoved) {
                inputPanel.vKeyboardMoved = true;
            }
        }
    }
}