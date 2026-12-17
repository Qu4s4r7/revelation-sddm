import QtQuick
import QtQuick.Controls

Item {
    id: btnRoot

    property string icon: ""
    property alias iconSource: btnRoot.icon
    property string label: ""
    property alias labelText: btnRoot.label
    property bool showLabel: label !== ""
    property bool active: false
    property string tooltipText: ""
    property real preferredWidth: -1
    property int iconSize: 15
    property string fontFamily: "SF Pro Display, Inter, Noto Sans, sans-serif"
    property int fontSize: 12
    property int fontWeight: Font.Medium
    property color contentColor: "#E6FFFFFF"
    property color activeContentColor: "#FFFFFF"
    property color backgroundColor: "#4DFFFFFF"
    property real backgroundOpacity: 1.0
    property color activeBackgroundColor: "#66FFFFFF"
    property real activeBackgroundOpacity: 1.0
    property int borderSize: 1
    property color borderColor: "#66FFFFFF"
    property int borderRadius: 15
    property int borderRadiusLeft: borderRadius
    property int borderRadiusRight: borderRadius

    signal clicked()

    readonly property bool isHighlighted: btnRoot.active || mouseArea.containsMouse

    implicitWidth: preferredWidth > 0 ? preferredWidth : (row.implicitWidth + (label !== "" && showLabel ? 18 : 10))
    width: implicitWidth
    implicitHeight: 30

    Rectangle {
        anchors.fill: parent
        color: btnRoot.isHighlighted ? btnRoot.activeBackgroundColor : btnRoot.backgroundColor
        opacity: btnRoot.isHighlighted ? btnRoot.activeBackgroundOpacity : btnRoot.backgroundOpacity
        border.width: btnRoot.borderSize
        border.color: btnRoot.borderColor

        topLeftRadius: btnRoot.borderRadiusLeft
        bottomLeftRadius: btnRoot.borderRadiusLeft
        topRightRadius: btnRoot.borderRadiusRight
        bottomRightRadius: btnRoot.borderRadiusRight
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Image {
            visible: btnRoot.icon !== ""
            source: btnRoot.icon
            width: btnRoot.iconSize
            height: btnRoot.iconSize
            sourceSize: Qt.size(btnRoot.iconSize * 2, btnRoot.iconSize * 2)
            fillMode: Image.PreserveAspectFit
            opacity: btnRoot.isHighlighted ? 1.0 : 0.9
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            visible: btnRoot.showLabel && btnRoot.label !== ""
            text: btnRoot.label
            color: btnRoot.isHighlighted ? btnRoot.activeContentColor : btnRoot.contentColor
            font.family: btnRoot.fontFamily
            font.pixelSize: btnRoot.fontSize
            font.weight: btnRoot.fontWeight
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    ToolTip.visible: mouseArea.containsMouse && btnRoot.tooltipText !== ""
    ToolTip.text: btnRoot.tooltipText
    ToolTip.delay: 400

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        enabled: btnRoot.enabled
        onClicked: btnRoot.clicked()
    }
}