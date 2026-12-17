import QtQuick
import QtQuick.Window
import QtQuick.Effects
import "../"

Item {
    id: inputRoot

    property alias text: textInput.text
    property alias input: textInput
    property string icon: ""
    property bool displayIcon: Config.passwordInputDisplayIcon
    property string placeholder: ""
    property bool isPassword: true
    property int inputMethodHints: Qt.ImhNone
    property bool splitBorderRadius: true
    property bool showHelpButton: false

    // Estilo y blur localizado en el input
    property color backgroundColor: '#f91a1a1b'
    property real backgroundOpacity: 1.0
    property color borderColor: "#40FFFFFF"
    property int borderWidth: 1
    property Item blurSource: null
    property int blurRadius: 24
    property real blurAmount: 1.0

    signal accepted()
    signal helpClicked()

    readonly property real scaleFactor: Config.automaticScale(Screen.devicePixelRatio)
    readonly property real cornerRadius: splitBorderRadius ? (height / 2) : 8

    property point mappedPos: Qt.point(0, 0)

    function updateMappedPos() {
        if (inputRoot.blurSource && inputRoot.parent) {
            mappedPos = inputRoot.mapToItem(inputRoot.blurSource, 0, 0);
        } else {
            mappedPos = Qt.point(0, 0);
        }
    }

    onXChanged: updateMappedPos()
    onYChanged: updateMappedPos()
    onWidthChanged: updateMappedPos()
    onHeightChanged: updateMappedPos()
    onBlurSourceChanged: updateMappedPos()
    Component.onCompleted: updateMappedPos()

    readonly property bool blurActive: inputRoot.blurSource !== null
                                       && inputRoot.width > 0
                                       && inputRoot.height > 0
                                       && inputRoot.blurRadius > 0
                                       && inputRoot.blurAmount > 0

    width: Config.passwordInputWidth * scaleFactor
    height: Config.passwordInputHeight * scaleFactor

    // 1. Recorta la porción exacta de backgroundSource detrás del input
    ShaderEffectSource {
        id: inputBgSource
        width: inputRoot.width
        height: inputRoot.height
        sourceItem: inputRoot.blurSource
        sourceRect: Qt.rect(
            inputRoot.mappedPos.x,
            inputRoot.mappedPos.y,
            inputRoot.width,
            inputRoot.height
        )
        live: true
        recursive: false
        hideSource: false
        visible: false
    }

    // 2. Máscara redondeada para que el blur respete la píldora
    Rectangle {
        id: inputMask
        width: inputRoot.width
        height: inputRoot.height
        radius: inputRoot.cornerRadius
        color: "#FFFFFF"
        visible: false
        layer.enabled: true
    }

    // 3. Aplica el blur solo dentro del área del input
    MultiEffect {
        id: inputBlurEffect
        anchors.fill: parent
        visible: inputRoot.blurActive
        source: inputBgSource
        blurEnabled: true
        blur: inputRoot.blurAmount
        blurMax: Math.min(64, Math.max(2, inputRoot.blurRadius))
        autoPaddingEnabled: false
        maskEnabled: true
        maskSource: inputMask
    }

    // 4. Rectángulo semitransparente encima del blur
    Rectangle {
        id: pillSurface
        anchors.fill: parent
        radius: inputRoot.cornerRadius
        color: inputRoot.backgroundColor
        opacity: inputRoot.backgroundOpacity
    }

    // 5. Contenido del input
    Row {
        id: innerRow
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 8
        spacing: 8

        Image {
            visible: inputRoot.displayIcon && inputRoot.icon !== ""
            source: inputRoot.icon
            width: Config.passwordInputIconSize * scaleFactor
            height: Config.passwordInputIconSize * scaleFactor
            sourceSize: Qt.size(width * 2, height * 2)
            fillMode: Image.PreserveAspectFit
            anchors.verticalCenter: parent.verticalCenter
            opacity: 0.9
        }

        Item {
            width: parent.width - (visibleIconWidth + helpBtnWidth + totalSpacing)
            height: parent.height

            readonly property real visibleIconWidth: (inputRoot.displayIcon && inputRoot.icon !== "")
                                                     ? (Config.passwordInputIconSize * scaleFactor) : 0
            readonly property real helpBtnWidth: inputRoot.showHelpButton ? (18 * scaleFactor) : 0
            readonly property real totalSpacing: (visibleIconWidth > 0 ? 8 : 0) + (inputRoot.showHelpButton ? 8 : 0)

            TextInput {
                id: textInput
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                color: Config.passwordInputContentColor
                font.family: Config.passwordInputFontFamily
                font.pixelSize: Config.passwordInputFontSize * scaleFactor
                echoMode: inputRoot.isPassword ? TextInput.Password : TextInput.Normal
                inputMethodHints: inputRoot.inputMethodHints
                clip: true

                Keys.onReturnPressed: inputRoot.accepted()
                Keys.onEnterPressed: inputRoot.accepted()
            }

            Text {
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                text: inputRoot.placeholder
                color: '#6d000000'
                font.family: Config.passwordInputFontFamily
                font.pixelSize: Config.passwordInputFontSize * scaleFactor
                font.weight: Font.Bold
                visible: textInput.text.length === 0 && !textInput.activeFocus
                elide: Text.ElideRight
            }
        }

        Rectangle {
            id: helpBtn
            visible: inputRoot.showHelpButton
            width: 18 * scaleFactor
            height: 18 * scaleFactor
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            color: helpMouse.containsMouse ? "#66000000" : "#44000000"

            Image {
                anchors.centerIn: parent
                source: Config.getIcon("help")
                width: 12 * scaleFactor
                height: 12 * scaleFactor
                sourceSize: Qt.size(width * 2, height * 2)
                fillMode: Image.PreserveAspectFit
            }

            MouseArea {
                id: helpMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: inputRoot.helpClicked()
            }
        }
    }
}