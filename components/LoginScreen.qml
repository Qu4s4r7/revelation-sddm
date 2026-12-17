import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import "../"

Item {
    id: loginScreen

    signal close()
    signal toggleLayoutPopup()

    state: "normal"
    property bool stateChanging: false
    property var textConstants: ({})
    property int sessionIndex: (typeof sessionModel !== "undefined" && sessionModel && sessionModel.lastIndex >= 0)
                               ? sessionModel.lastIndex : 0

    // Fondo para el efecto blur localizado en los controles
    property Item backgroundSource: (typeof backgroundImage !== "undefined") ? backgroundImage : null
    property int controlBlurRadius: 28

    readonly property alias password: password
    readonly property alias loginButton: loginButton
    readonly property alias loginContainer: loginContainer

    property bool showKeyboard: !Config.virtualKeyboardStartHidden
    property bool foundUsers: (typeof userModel !== "undefined" && userModel) ? (userModel.count > 0) : false

    property int userIndex: 0
    property string userName: ""
    property string userRealName: ""
    property string userIcon: ""
    property bool userNeedsPassword: true

    readonly property real scaleFactor: Config.automaticScale(Screen.devicePixelRatio)

    function safeStateChange(newState) {
        if (!stateChanging) {
            stateChanging = true;
            state = newState;
            stateChanging = false;
        }
    }

    onStateChanged: {
        if (state === "normal") {
            resetFocus();
        }
    }

    onShowKeyboardChanged: {
        if (showKeyboard && state === "normal") {
            resetFocus();
        }
    }

    function syncUserFromModel() {
        if (!foundUsers) return;
        var idx = (userModel.lastIndex >= 0 && userModel.lastIndex < userModel.count)
                    ? userModel.lastIndex : 0;
        var modelIdx = userModel.index(idx, 0);
        var rawName = userModel.data(modelIdx, Qt.UserRole + 1);
        var rawReal = userModel.data(modelIdx, Qt.UserRole + 2);
        var rawIcon = userModel.data(modelIdx, Qt.UserRole + 4);

        userIndex = idx;
        userName = rawName ? String(rawName) : "";
        userRealName = rawReal ? String(rawReal) : userName;
        userIcon = rawIcon ? String(rawIcon) : String(Config.getIcon("user-default"));
    }

    Component.onCompleted: {
        syncUserFromModel();
        loginContainer.scale = 1.0;
        if (!foundUsers) {
            userSelector.visible = false;
            noUsersLoginArea.visible = true;
        }
        resetFocus();
    }

    function login() {
        var user = foundUsers ? userName : userInput.text;
        if (user && user !== "") {
            safeStateChange("authenticating");
            sddm.login(user, password.text, sessionIndex);
        } else {
            loginMessage.warn("Ingresa tu usuario", "error");
        }
    }

    Connections {
        target: sddm

        function onLoginSucceeded() {
            loginContainer.scale = 0.0;
        }

        function onLoginFailed() {
            safeStateChange("normal");
            loginMessage.warn("Contraseña incorrecta. Inténtalo de nuevo.", "error");
            password.text = "";
            shakeAnim.start();
        }

        function onInformationMessage(message) {
            loginMessage.warn(message, "error");
        }
    }

    function updateCapsLock() {
        var capsOn = (typeof root !== "undefined") ? Boolean(root.capsLockOn) : false;
        if (capsOn && loginScreen.state !== "authenticating") {
            loginMessage.warn("Bloq Mayús activado", "warning");
        } else {
            loginMessage.clear();
        }
    }

    function resetFocus() {
        if (!loginScreen.foundUsers) {
            if (userInput.input && userInput.input.forceActiveFocus)
                userInput.input.forceActiveFocus();
        } else if (loginScreen.userNeedsPassword) {
            if (password.input && password.input.forceActiveFocus)
                password.input.forceActiveFocus();
        } else {
            loginButton.forceActiveFocus();
        }
    }

    Item {
        id: loginContainer
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Config.loginAreaMargin >= 0 ? Config.loginAreaMargin : 86
        width: Math.max(userSelector.width, loginLayout.width)
        height: childrenRect.height
        scale: 0.5

        Behavior on scale {
            enabled: Config.enableAnimations
            NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
        }

        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: loginArea; property: "x"; to: loginArea.x - 8; duration: 55 }
            NumberAnimation { target: loginArea; property: "x"; to: loginArea.x + 8; duration: 55 }
            NumberAnimation { target: loginArea; property: "x"; to: loginArea.x - 5; duration: 50 }
            NumberAnimation { target: loginArea; property: "x"; to: loginArea.x + 5; duration: 50 }
            NumberAnimation { target: loginArea; property: "x"; to: loginArea.x; duration: 45 }
        }

        Item {
            id: noUsersLoginArea
            visible: false
            anchors.horizontalCenter: parent.horizontalCenter
            width: Config.passwordInputWidth * scaleFactor
            height: childrenRect.height

            Text {
                id: noUsersMessage
                width: parent.width
                text: "No se encontraron usuarios. Escribe tu usuario:"
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                color: Config.warningMessageErrorColor
                font.pixelSize: Config.warningMessageFontSize * scaleFactor
                font.family: Config.warningMessageFontFamily
            }

            Input {
                id: userInput
                anchors.top: noUsersMessage.bottom
                anchors.topMargin: 8
                width: parent.width
                blurSource: loginScreen.backgroundSource
                blurRadius: loginScreen.controlBlurRadius
                backgroundColor: "#2EFFFFFF"
                backgroundOpacity: 1.0
                icon: Config.getIcon("user-default")
                placeholder: "Usuario"
                isPassword: false
                splitBorderRadius: true
                enabled: loginScreen.state !== "authenticating"
                onAccepted: loginScreen.login()
            }
        }

        UserSelector {
            id: userSelector
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            listUsers: loginScreen.state === "selectingUser" || Config.avatarAlwaysActive
            enabled: loginScreen.state !== "authenticating"
            onOpenUserList: safeStateChange("selectingUser")
            onCloseUserList: {
                safeStateChange("normal");
                loginScreen.resetFocus();
            }
            onUserChanged: (index, name, realName, icon, needsPassword) => {
                if (loginScreen.foundUsers) {
                    loginScreen.userIndex = (index !== undefined && index >= 0) ? index : 0;
                    loginScreen.userName = name ? String(name) : "";
                    loginScreen.userRealName = realName ? String(realName) : loginScreen.userName;
                    loginScreen.userIcon = icon ? String(icon) : String(Config.getIcon("user-default"));
                    loginScreen.userNeedsPassword = (needsPassword !== undefined) ? Boolean(needsPassword) : true;
                    if (loginScreen.state === "normal") {
                        loginScreen.resetFocus();
                    }
                }
            }
        }

        Column {
            id: loginLayout
            anchors.top: userSelector.bottom
            anchors.topMargin: Config.usernameMargin
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Config.passwordInputMarginTop

            Text {
                id: activeUserName
                anchors.horizontalCenter: parent.horizontalCenter
                visible: loginScreen.foundUsers
                text: loginScreen.userRealName || loginScreen.userName || "Usuario"
                font.family: Config.usernameFontFamily
                font.weight: Config.usernameFontWeight
                font.pixelSize: Config.usernameFontSize * scaleFactor
                color: Config.usernameColor
            }

            RowLayout {
                id: loginArea
                anchors.horizontalCenter: parent.horizontalCenter
                visible: loginScreen.state !== "authenticating"
                height: Config.passwordInputHeight * scaleFactor
                spacing: 8

                Input {
                    id: password
                    enabled: loginScreen.state === "normal"
                    visible: loginScreen.userNeedsPassword || !loginScreen.foundUsers
                    blurSource: loginScreen.backgroundSource
                    blurRadius: loginScreen.controlBlurRadius
                    backgroundColor: "#2EFFFFFF"
                    backgroundOpacity: 1.0
                    icon: Config.getIcon(Config.passwordInputIcon)
                    placeholder: "Contraseña"
                    isPassword: true
                    splitBorderRadius: true
                    showHelpButton: false
                    onAccepted: loginScreen.login()
                }

                Rectangle {
                    id: helpCircle
                    width: parent.height
                    height: parent.height
                    radius: width / 2
                    Layout.alignment: Qt.AlignVCenter
                    visible: loginScreen.userNeedsPassword || !loginScreen.foundUsers
                    color: helpArea.containsMouse ? "#55000000" : '#85565658'

                    Image {
                        anchors.centerIn: parent
                        source: Config.getIcon("help")
                        width: 24 * scaleFactor
                        height: 24 * scaleFactor
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectFit
                    }

                    MouseArea {
                        id: helpArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            loginMessage.warn("Escribe tu clave y presiona Enter para iniciar sesión", "normal");
                        }
                    }
                }

                IconButton {
                    id: loginButton
                    height: password.height
                    visible: !Config.loginButtonHideIfNotNeeded || !loginScreen.userNeedsPassword
                    enabled: loginScreen.state !== "selectingUser" && loginScreen.state !== "authenticating"
                    icon: Config.getIcon(Config.loginButtonIcon)
                    label: "Entrar"
                    showLabel: Config.loginButtonShowTextIfNoPassword && !loginScreen.userNeedsPassword
                    iconSize: Config.loginButtonIconSize
                    fontFamily: Config.loginButtonFontFamily
                    fontSize: Config.loginButtonFontSize
                    fontWeight: Config.loginButtonFontWeight
                    contentColor: Config.loginButtonContentColor
                    activeContentColor: Config.loginButtonActiveContentColor
                    backgroundColor: "#2EFFFFFF"
                    backgroundOpacity: 1.0
                    activeBackgroundColor: "#4DFFFFFF"
                    activeBackgroundOpacity: 1.0
                    borderSize: Config.loginButtonBorderSize
                    borderColor: Config.loginButtonBorderColor
                    borderRadiusLeft: Config.loginButtonBorderRadiusLeft
                    borderRadiusRight: Config.loginButtonBorderRadiusRight
                    onClicked: loginScreen.login()
                }
            }

            Spinner {
                id: spinner
                anchors.horizontalCenter: parent.horizontalCenter
                visible: loginScreen.state === "authenticating"
                opacity: visible ? 1.0 : 0.0
            }

            Text {
                id: loginMessage
                anchors.horizontalCenter: parent.horizontalCenter
                property bool capslockWarning: false
                font.pixelSize: Config.warningMessageFontSize * scaleFactor
                font.family: Config.warningMessageFontFamily
                font.weight: Font.Bold
                color: Config.warningMessageNormalColor
                text: "Se requiere tu contraseña para iniciar sesión"
                visible: text !== "" && loginScreen.state !== "authenticating"
                horizontalAlignment: Text.AlignHCenter

                function warn(message, type) {
                    text = message;
                    color = type === "error" ? Config.warningMessageErrorColor
                          : (type === "warning" ? Config.warningMessageWarningColor : Config.warningMessageNormalColor);
                    capslockWarning = (message === "Bloq Mayús activado");
                }

                function clear() {
                    text = "Se requiere tu contraseña para iniciar sesión";
                    color = Config.warningMessageNormalColor;
                    capslockWarning = false;
                }
            }
        }
    }

    Keys.onPressed: function (event) {
        if (event.key === Qt.Key_Escape) {
            if (loginScreen.state === "authenticating") {
                event.accepted = false;
                return;
            }
            password.text = "";
            if (loginScreen.state === "selectingUser") {
                safeStateChange("normal");
                loginScreen.resetFocus();
            }
            event.accepted = true;
        } else if (event.key === Qt.Key_CapsLock) {
            if (typeof root !== "undefined") {
                root.capsLockOn = !root.capsLockOn;
            }
            loginScreen.updateCapsLock();
            event.accepted = true;
        }
    }
}