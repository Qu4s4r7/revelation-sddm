import QtQuick
import QtQuick.Effects
import "../"

Item {
    id: blurRoot

    property Item sourceItem: null
    property int blurRadius: 28
    property int topLeftRadius: 15
    property int topRightRadius: 15
    property int bottomLeftRadius: 15
    property int bottomRightRadius: 15
    property color tintColor: "#33FFFFFF"
    property color borderColor: "#66FFFFFF"
    property int borderWidth: 1

    readonly property point mappedPos: (sourceItem && blurRoot.parent)
                                     ? blurRoot.mapToItem(sourceItem, 0, 0)
                                     : Qt.point(0, 0)

    ShaderEffectSource {
        id: cropSource
        anchors.fill: parent
        visible: false
        sourceItem: blurRoot.sourceItem
        live: Config.enableAnimations
        recursive: false
        sourceRect: Qt.rect(
            blurRoot.mappedPos.x,
            blurRoot.mappedPos.y,
            blurRoot.width,
            blurRoot.height
        )
    }

    Item {
        id: maskedBlur
        anchors.fill: parent
        visible: blurRoot.sourceItem !== null && blurRoot.blurRadius > 0
        layer.enabled: true
        layer.smooth: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: maskRect
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }

        MultiEffect {
            anchors.fill: parent
            source: cropSource
            blurEnabled: blurRoot.blurRadius > 0
            blur: blurRoot.blurRadius > 0 ? 1.0 : 0.0
            blurMax: blurRoot.blurRadius
            autoPaddingEnabled: false
        }

        Rectangle {
            id: maskRect
            anchors.fill: parent
            visible: false
            layer.enabled: true
            color: "transparent"

            Rectangle {
                anchors.fill: parent
                color: "#FFFFFF"
                topLeftRadius: blurRoot.topLeftRadius
                topRightRadius: blurRoot.topRightRadius
                bottomLeftRadius: blurRoot.bottomLeftRadius
                bottomRightRadius: blurRoot.bottomRightRadius
            }
        }
    }

    // Capa translúcida + borde encima del blur
    Rectangle {
        anchors.fill: parent
        color: blurRoot.tintColor
        border.color: blurRoot.borderColor
        border.width: blurRoot.borderWidth
        topLeftRadius: blurRoot.topLeftRadius
        topRightRadius: blurRoot.topRightRadius
        bottomLeftRadius: blurRoot.bottomLeftRadius
        bottomRightRadius: blurRoot.bottomRightRadius
    }
}