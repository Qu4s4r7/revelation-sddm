import QtQuick

Column {
    id: clockComp
    spacing: 2

    Text {
        id: dateText
        anchors.horizontalCenter: parent.horizontalCenter
        color: "#f0ffffff"
        font.family: config.Font
        font.pixelSize: 18
        font.weight: Font.Medium
        text: Qt.formatDate(new Date(), "ddd d 'de' MMM")
    }

    Text {
        id: timeText
        anchors.horizontalCenter: parent.horizontalCenter
        color: "#ffffff"
        font.family: config.Font
        font.pixelSize: 92
        font.weight: Font.Bold
        text: Qt.formatTime(new Date(), "h:mm")
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            timeText.text = Qt.formatTime(new Date(), "h:mm")
            dateText.text = Qt.formatDate(new Date(), "ddd d 'de' MMM")
        }
    }
}