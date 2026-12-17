import QtQuick
import QtQuick.Window
import QtQuick.Effects
import "../"

Item {
    id: selector

    property bool listUsers: false
    property string orientation: "horizontal"

    signal openUserList()
    signal closeUserList()
    signal userChanged(int index, string name, string realName, string icon, bool needsPassword)

    readonly property real scaleFactor: Config.automaticScale(Screen.devicePixelRatio)
    readonly property int avatarSize: Math.round(Config.avatarActiveSize * scaleFactor)

    property int currentIndex: (userModel.lastIndex >= 0 && userModel.lastIndex < userModel.count)
                             ? userModel.lastIndex : 0

    width: avatarSize
    height: avatarSize

    function emitCurrent() {
        if (userModel.count === 0) return;
        var idx = userModel.index(currentIndex, 0);
        var uname = userModel.data(idx, Qt.UserRole + 1) || "";
        var rname = userModel.data(idx, Qt.UserRole + 2) || uname;
        var icon = userModel.data(idx, Qt.UserRole + 4) || Config.getIcon("user-default");
        userChanged(currentIndex, uname, rname, icon, true);
    }

    function nextUser() {
        if (userModel.count === 0) return;
        currentIndex = (currentIndex + 1) % userModel.count;
        emitCurrent();
    }

    function prevUser() {
        if (userModel.count === 0) return;
        currentIndex = (currentIndex - 1 + userModel.count) % userModel.count;
        emitCurrent();
    }

    Component.onCompleted: emitCurrent()

    // Fondo circular base detrás del avatar
    Rectangle {
        id: avatarBase
        anchors.fill: parent
        radius: width / 2
        color: "#44FFFFFF"
    }

    // Máscara circular renderizada con capa activa
    Item {
        id: circleMask
        width: selector.avatarSize
        height: selector.avatarSize
        visible: false
        layer.enabled: true

        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "#FFFFFF"
        }
    }

    // Imagen original oculta usada como fuente del efecto
    Image {
        id: rawAvatar
        width: selector.avatarSize
        height: selector.avatarSize
        visible: false
        source: {
            if (userModel.count === 0) return Config.getIcon("user-default");
            var icon = userModel.data(userModel.index(selector.currentIndex, 0), Qt.UserRole + 4);
            return icon || Config.getIcon("user-default");
        }
        fillMode: Image.PreserveAspectCrop
        smooth: true
        mipmap: true
        sourceSize: Qt.size(selector.avatarSize * 2, selector.avatarSize * 2)
    }

    // Avatar recortado en círculo mediante MultiEffect
    MultiEffect {
        id: maskedAvatar
        anchors.fill: parent
        source: rawAvatar
        maskEnabled: true
        maskSource: circleMask
        autoPaddingEnabled: false
    }

    // Aro exterior circular
    Rectangle {
        id: avatarBorder
        anchors.fill: parent
        radius: width / 2
        color: "transparent"
        border.width: Config.avatarActiveBorderSize
        border.color: Config.avatarActiveBorderColor
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (userModel.count > 1) {
                selector.nextUser();
                selector.openUserList();
            }
        }
    }
}