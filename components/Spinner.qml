import QtQuick
import QtQuick.Window
import "../"

Item {
    id: spinnerContainer

    readonly property real scaleFactor: Config.automaticScale(Screen.devicePixelRatio)

    width: (spinnerImg.width + (Config.spinnerDisplayText ? (Config.spinnerSpacing * scaleFactor + spinnerLabel.implicitWidth) : 0))
    height: Math.max(spinnerImg.height, Config.spinnerDisplayText ? spinnerLabel.implicitHeight : 0)

    Image {
        id: spinnerImg
        source: Config.getIcon(Config.spinnerIcon)
        width: Config.spinnerIconSize * scaleFactor
        height: width
        sourceSize: Qt.size(width * 2, height * 2)
        fillMode: Image.PreserveAspectFit
        anchors.verticalCenter: parent.verticalCenter

        RotationAnimation on rotation {
            from: 0
            to: 360
            duration: 950
            loops: Animation.Infinite
            running: spinnerContainer.visible && Config.enableAnimations
        }
    }

    Text {
        id: spinnerLabel
        visible: Config.spinnerDisplayText
        anchors.left: spinnerImg.right
        anchors.leftMargin: Config.spinnerSpacing * scaleFactor
        anchors.verticalCenter: parent.verticalCenter
        text: Config.spinnerText
        color: Config.spinnerColor
        font.family: Config.spinnerFontFamily
        font.pixelSize: Config.spinnerFontSize * scaleFactor
        font.weight: Config.spinnerFontWeight
    }
}