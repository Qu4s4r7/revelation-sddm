import QtQuick
import QtQuick.Effects
import QtQuick.VirtualKeyboard
import QtQuick.VirtualKeyboard.Styles

KeyboardStyle {
    id: vkeyboardStyle

    readonly property bool compactSelectionList: [InputEngine.InputMode.Pinyin, InputEngine.InputMode.Cangjie, InputEngine.InputMode.Zhuyin].indexOf(InputContext.inputEngine.inputMode) !== -1
    readonly property string fontFamily: "SF Pro Display, Inter, Noto Sans, sans-serif"
    readonly property real keyBackgroundMargin: Math.round(7 * scaleHint)
    readonly property real keyContentMargin: Math.round(36 * scaleHint)
    readonly property real keyIconScale: scaleHint * 0.8
    readonly property string resourcePrefix: Qt.resolvedUrl("../../../../assets/icons/")
    readonly property bool animationsEnabled: true

    readonly property string inputLocale: InputContext.locale

    // Paleta Revelation-SDDM: oscuro translúcido + acento cian
    property color primaryColor: "#7FD4EC"
    property color primaryLightColor: "#4D7FD4EC"
    property color primaryDarkColor: "#1EFFFFFF"
    property color textOnPrimaryColor: "#F5FFFFFF"
    property color secondaryColor: "#24121214"
    property color secondaryLightColor: "#7FD4EC"
    property color textOnSecondaryColor: "#F5FFFFFF"

    property color normalKeyBackgroundColor: primaryDarkColor
    property color highlightedKeyBackgroundColor: primaryLightColor
    property real highlightedKeyBackgroundOpacity: 0.95
    property real normalKeyBackgroundOpacity: 0.85
    property color capsLockKeyAccentColor: "#7FD4EC"
    property color modeKeyAccentColor: "#7FD4EC"
    property color keyTextColor: textOnPrimaryColor
    property color keySmallTextColor: "#B3FFFFFF"
    property color popupBackgroundColor: "#EB121214"
    property color popupBorderColor: "#557FD4EC"
    property color popupTextColor: textOnPrimaryColor
    property color popupHighlightColor: "#407FD4EC"
    property color selectionListTextColor: textOnPrimaryColor
    property color selectionListSeparatorColor: "#407FD4EC"
    property color selectionListBackgroundColor: "#121214"
    property color navigationHighlightColor: "#7FD4EC"

    property real inputLocaleIndicatorOpacity: 1.0
    property Timer inputLocaleIndicatorHighlightTimer: Timer {
        interval: 1000
        onTriggered: inputLocaleIndicatorOpacity = 0.55
    }
    onInputLocaleChanged: {
        inputLocaleIndicatorOpacity = 1.0;
        inputLocaleIndicatorHighlightTimer.restart();
    }

    Component.onDestruction: {
        if (inputLocaleIndicatorHighlightTimer) {
            inputLocaleIndicatorHighlightTimer.running = false;
            inputLocaleIndicatorHighlightTimer.stop();
        }
    }

    property Component component_settingsIcon: Component {
        Item {
            Image {
                id: settingsIcon
                sourceSize.width: Math.max(16, Math.round(72 * keyIconScale))
                sourceSize.height: Math.max(16, Math.round(72 * keyIconScale))
                smooth: true
                source: resourcePrefix + "settings.svg"
                visible: false
            }
            MultiEffect {
                id: settingsIconEffect
                source: settingsIcon
                anchors.fill: settingsIcon
                colorization: 1
                colorizationColor: vkeyboardStyle.textOnPrimaryColor
            }
        }
    }

    keyboardDesignWidth: 2560
    keyboardDesignHeight: 800
    keyboardRelativeLeftMargin: 10 / keyboardDesignWidth
    keyboardRelativeRightMargin: 10 / keyboardDesignWidth
    keyboardRelativeTopMargin: 10 / keyboardDesignHeight
    keyboardRelativeBottomMargin: 10 / keyboardDesignHeight

    keyboardBackground: Rectangle {
        radius: 18
        color: "#CC121214"
        border.width: 1
        border.color: "#40FFFFFF"
    }

    keyPanel: KeyPanel {
        id: keyPanel
        Item {
            id: keyBackground
            anchors.fill: keyPanel
            anchors.margins: keyBackgroundMargin

            Rectangle {
                id: keyBg
                anchors.fill: parent
                radius: 10
                color: control && control.highlighted ? highlightedKeyBackgroundColor : normalKeyBackgroundColor
                opacity: control && control.highlighted ? highlightedKeyBackgroundOpacity : normalKeyBackgroundOpacity
                border.width: 1
                border.color: control && control.pressed ? "#7FD4EC" : "#28FFFFFF"
            }

            Text {
                id: keySmallText
                text: control.smallText
                visible: control.smallTextVisible
                color: keySmallTextColor
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: keyContentMargin / 3
                font {
                    family: fontFamily
                    weight: Font.Normal
                    pixelSize: Math.max(10, Math.round(56 * scaleHint))
                    capitalization: control.uppercased ? Font.AllUppercase : Font.MixedCase
                }
            }

            Loader {
                id: loader_settingsIcon
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: keyContentMargin / 3
            }

            Text {
                id: keyText
                text: control.displayText
                color: control && control.pressed ? "#7FD4EC" : keyTextColor
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: control.displayText.length > 1 ? Text.AlignVCenter : Text.AlignBottom
                anchors.fill: parent
                anchors.leftMargin: keyContentMargin
                anchors.topMargin: keyContentMargin
                anchors.rightMargin: keyContentMargin
                anchors.bottomMargin: keyContentMargin
                font {
                    family: fontFamily
                    weight: Font.Bold
                    pixelSize: Math.max(12, Math.round(58 * scaleHint))
                    capitalization: control.uppercased ? Font.AllUppercase : Font.MixedCase
                }
            }

            states: [
                State {
                    when: control.smallText === "\u2699" && control.smallTextVisible
                    PropertyChanges {
                        target: keySmallText
                        visible: false
                    }
                    PropertyChanges {
                        target: loader_settingsIcon
                        sourceComponent: component_settingsIcon
                    }
                }
            ]
        }

        states: [
            State {
                name: "pressed"
                when: control.pressed
                PropertyChanges {
                    target: keyBg
                    color: "#407FD4EC"
                    opacity: 1.0
                }
            },
            State {
                name: "disabled"
                when: !control.enabled
                PropertyChanges {
                    target: keyBg
                    opacity: 0.35
                }
                PropertyChanges {
                    target: keyText
                    opacity: 0.25
                }
            }
        ]
    }

    backspaceKeyPanel: KeyPanel {
        id: backspaceKeyPanel
        Item {
            id: backspaceKeyBackground
            anchors.fill: backspaceKeyPanel
            anchors.margins: keyBackgroundMargin

            Rectangle {
                id: backspaceBgRect
                anchors.fill: parent
                radius: 10
                color: control && control.highlighted ? highlightedKeyBackgroundColor : normalKeyBackgroundColor
                opacity: control && control.highlighted ? highlightedKeyBackgroundOpacity : normalKeyBackgroundOpacity
                border.width: 1
                border.color: control && control.pressed ? "#7FD4EC" : "#28FFFFFF"
            }

            Image {
                id: backspaceKeyIcon
                anchors.centerIn: parent
                width: Math.max(16, Math.round(92 * keyIconScale))
                height: width
                sourceSize.width: Math.max(16, Math.round(width))
                sourceSize.height: Math.max(16, Math.round(height))
                smooth: true
                source: resourcePrefix + "backspace.svg"
                visible: false
            }

            MultiEffect {
                id: backspaceIconEffect
                source: backspaceKeyIcon
                anchors.fill: backspaceKeyIcon
                colorization: 1
                colorizationColor: control && control.pressed ? "#7FD4EC" : vkeyboardStyle.textOnPrimaryColor
                antialiasing: true
            }
        }

        states: [
            State {
                name: "pressed"
                when: control.pressed
                PropertyChanges {
                    target: backspaceBgRect
                    color: "#407FD4EC"
                    opacity: 1.0
                }
            },
            State {
                name: "disabled"
                when: !control.enabled
                PropertyChanges {
                    target: backspaceBgRect
                    opacity: 0.35
                }
            }
        ]
    }

    languageKeyPanel: KeyPanel {
        id: languageKeyPanel
        Item {
            id: languageKeyBackground
            anchors.fill: languageKeyPanel
            anchors.margins: keyBackgroundMargin

            Rectangle {
                id: languageBgRect
                anchors.fill: parent
                radius: 10
                color: control && control.highlighted ? highlightedKeyBackgroundColor : normalKeyBackgroundColor
                opacity: control && control.highlighted ? highlightedKeyBackgroundOpacity : normalKeyBackgroundOpacity
                border.width: 1
                border.color: control && control.pressed ? "#7FD4EC" : "#28FFFFFF"
            }

            Image {
                id: languageKeyIcon
                anchors.centerIn: parent
                width: Math.max(16, Math.round(92 * keyIconScale))
                height: width
                sourceSize.width: Math.max(16, Math.round(width))
                sourceSize.height: Math.max(16, Math.round(height))
                smooth: true
                source: resourcePrefix + "language.svg"
                visible: false
            }

            MultiEffect {
                id: languageIconEffect
                source: languageKeyIcon
                anchors.fill: languageKeyIcon
                colorization: 1
                colorizationColor: control && control.pressed ? "#7FD4EC" : vkeyboardStyle.textOnPrimaryColor
                antialiasing: true
            }
        }

        states: [
            State {
                name: "pressed"
                when: control.pressed
                PropertyChanges {
                    target: languageBgRect
                    color: "#407FD4EC"
                    opacity: 1.0
                }
            },
            State {
                name: "disabled"
                when: !control.enabled
                PropertyChanges {
                    target: languageBgRect
                    opacity: 0.35
                }
            }
        ]
    }

    enterKeyPanel: KeyPanel {
        id: enterKeyPanel
        Item {
            id: enterKeyBackground
            anchors.fill: enterKeyPanel
            anchors.margins: keyBackgroundMargin

            Rectangle {
                id: enterBgRect
                anchors.fill: parent
                radius: 10
                color: control && control.pressed ? "#667FD4EC" : "#337FD4EC"
                border.width: 1
                border.color: "#7FD4EC"
            }

            Image {
                id: enterKeyIcon
                anchors.centerIn: parent
                readonly property int iconBaseSize: {
                    if (!control) return 80;
                    switch (control.actionId) {
                    case EnterKeyAction.Go:
                    case EnterKeyAction.Send:
                    case EnterKeyAction.Next:
                    case EnterKeyAction.Done:
                        return 119;
                    case EnterKeyAction.Search:
                        return 148;
                    default:
                        return 80;
                    }
                }
                width: Math.max(16, Math.round(iconBaseSize * keyIconScale))
                height: width
                sourceSize.width: Math.max(16, Math.round(width))
                sourceSize.height: Math.max(16, Math.round(height))
                smooth: true
                source: resourcePrefix + "enter-key.svg"
                visible: false
            }

            MultiEffect {
                id: enterIconEffect
                source: enterKeyIcon
                anchors.fill: enterKeyIcon
                colorization: 1
                visible: enterKeyText.text.length === 0
                colorizationColor: "#FFFFFF"
                antialiasing: true
            }

            Text {
                id: enterKeyText
                visible: text.length !== 0
                text: control && control.actionId !== EnterKeyAction.None ? control.displayText : ""
                clip: true
                fontSizeMode: Text.HorizontalFit
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                color: "#FFFFFF"
                font {
                    family: fontFamily
                    weight: Font.SemiBold
                    pixelSize: Math.max(12, Math.round(48 * scaleHint))
                    capitalization: Font.AllUppercase
                }
                anchors.fill: parent
                anchors.margins: Math.round(40 * scaleHint)
            }
        }

        states: [
            State {
                name: "pressed"
                when: control.pressed
                PropertyChanges {
                    target: enterBgRect
                    color: "#807FD4EC"
                }
            },
            State {
                name: "disabled"
                when: !control.enabled
                PropertyChanges {
                    target: enterBgRect
                    opacity: 0.35
                }
            }
        ]
    }

    hideKeyPanel: KeyPanel {
        id: hideKeyPanel
        Item {
            id: hideKeyBackground
            anchors.fill: hideKeyPanel
            anchors.margins: keyBackgroundMargin

            Rectangle {
                id: hideBgRect
                anchors.fill: parent
                radius: 10
                color: control && control.highlighted ? highlightedKeyBackgroundColor : normalKeyBackgroundColor
                opacity: control && control.highlighted ? highlightedKeyBackgroundOpacity : normalKeyBackgroundOpacity
                border.width: 1
                border.color: control && control.pressed ? "#7FD4EC" : "#28FFFFFF"
            }

            Image {
                id: hideKeyIcon
                anchors.centerIn: parent
                width: Math.max(16, Math.round(112 * keyIconScale))
                height: width
                sourceSize.width: Math.max(16, Math.round(width))
                sourceSize.height: Math.max(16, Math.round(height))
                smooth: true
                source: resourcePrefix + "hidekeyboard.svg"
                visible: false
            }

            MultiEffect {
                id: hideIconEffect
                source: hideKeyIcon
                anchors.fill: hideKeyIcon
                colorization: 1
                colorizationColor: control && control.pressed ? "#7FD4EC" : vkeyboardStyle.textOnPrimaryColor
                antialiasing: true
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (typeof root !== "undefined") {
                        root.virtualKeyboardVisible = false;
                    }
                }
            }
        }

        states: [
            State {
                name: "pressed"
                when: control.pressed
                PropertyChanges {
                    target: hideBgRect
                    color: "#407FD4EC"
                    opacity: 1.0
                }
            },
            State {
                name: "disabled"
                when: !control.enabled
                PropertyChanges {
                    target: hideBgRect
                    opacity: 0.35
                }
            }
        ]
    }

    shiftKeyPanel: KeyPanel {
        id: shiftKeyPanel
        Item {
            id: shiftKeyBackground
            anchors.fill: shiftKeyPanel
            anchors.margins: keyBackgroundMargin

            Rectangle {
                id: shiftBgRect
                anchors.fill: parent
                radius: 10
                color: control && control.highlighted ? highlightedKeyBackgroundColor : normalKeyBackgroundColor
                opacity: control && control.highlighted ? highlightedKeyBackgroundOpacity : normalKeyBackgroundOpacity
                border.width: 1
                border.color: InputContext.capsLockActive || InputContext.shiftActive ? "#7FD4EC" : "#28FFFFFF"
            }

            Image {
                id: shiftKeyIcon
                anchors.centerIn: parent
                width: Math.max(16, Math.round(92 * keyIconScale))
                height: width
                sourceSize.width: Math.max(16, Math.round(width))
                sourceSize.height: Math.max(16, Math.round(height))
                smooth: true
                source: resourcePrefix + "shift.svg"
                visible: false
            }

            MultiEffect {
                id: shiftKeyColor
                source: shiftKeyIcon
                anchors.fill: shiftKeyIcon
                colorization: 1
                colorizationColor: InputContext.capsLockActive || InputContext.shiftActive ? "#7FD4EC" : vkeyboardStyle.textOnPrimaryColor
                antialiasing: true
            }

            states: [
                State {
                    name: "capsLockActive"
                    when: InputContext.capsLockActive
                    PropertyChanges {
                        target: shiftBgRect
                        color: "#407FD4EC"
                        opacity: 1.0
                    }
                    PropertyChanges {
                        target: shiftKeyIcon
                        source: resourcePrefix + "shift-upper.svg"
                    }
                },
                State {
                    name: "shiftActive"
                    when: InputContext.shiftActive
                    PropertyChanges {
                        target: shiftBgRect
                        color: "#337FD4EC"
                        opacity: 1.0
                    }
                    PropertyChanges {
                        target: shiftKeyIcon
                        source: resourcePrefix + "shift-fill.svg"
                    }
                }
            ]
        }

        states: [
            State {
                name: "pressed"
                when: control.pressed
                PropertyChanges {
                    target: shiftBgRect
                    color: "#407FD4EC"
                    opacity: 1.0
                }
            },
            State {
                name: "disabled"
                when: !control.enabled
                PropertyChanges {
                    target: shiftBgRect
                    opacity: 0.35
                }
            }
        ]
    }

    spaceKeyPanel: KeyPanel {
        id: spaceKeyPanel
        Item {
            id: spaceKeyBackground
            anchors.fill: spaceKeyPanel
            anchors.margins: keyBackgroundMargin

            Rectangle {
                id: spaceBgRect
                anchors.fill: parent
                radius: 10
                color: control && control.highlighted ? highlightedKeyBackgroundColor : normalKeyBackgroundColor
                opacity: control && control.highlighted ? highlightedKeyBackgroundOpacity : normalKeyBackgroundOpacity
                border.width: 1
                border.color: control && control.pressed ? "#7FD4EC" : "#28FFFFFF"
            }

            Text {
                id: spaceKeyText
                text: Qt.locale(InputContext.locale).nativeLanguageName
                color: control && control.pressed ? "#7FD4EC" : keyTextColor
                opacity: inputLocaleIndicatorOpacity
                Behavior on opacity {
                    enabled: vkeyboardStyle.animationsEnabled
                    PropertyAnimation {
                        duration: 250
                    }
                }
                anchors.centerIn: parent
                font {
                    family: fontFamily
                    weight: Font.Normal
                    pixelSize: Math.max(12, Math.round(54 * scaleHint))
                }
            }
        }

        states: [
            State {
                name: "pressed"
                when: control.pressed
                PropertyChanges {
                    target: spaceBgRect
                    color: "#407FD4EC"
                    opacity: 1.0
                }
            },
            State {
                name: "disabled"
                when: !control.enabled
                PropertyChanges {
                    target: spaceBgRect
                    opacity: 0.35
                }
            }
        ]
    }

    symbolKeyPanel: KeyPanel {
        id: symbolKeyPanel
        Item {
            id: symbolKeyBackground
            anchors.fill: symbolKeyPanel
            anchors.margins: keyBackgroundMargin

            Rectangle {
                id: symbolBgRect
                anchors.fill: parent
                radius: 10
                color: control && control.highlighted ? highlightedKeyBackgroundColor : normalKeyBackgroundColor
                opacity: control && control.highlighted ? highlightedKeyBackgroundOpacity : normalKeyBackgroundOpacity
                border.width: 1
                border.color: control && control.pressed ? "#7FD4EC" : "#28FFFFFF"
            }

            Text {
                id: symbolKeyText
                text: control.displayText
                color: control && control.pressed ? "#7FD4EC" : keyTextColor
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                anchors.fill: parent
                anchors.margins: keyContentMargin
                font {
                    family: fontFamily
                    weight: Font.Medium
                    pixelSize: Math.max(12, Math.round(56 * scaleHint))
                    capitalization: Font.AllUppercase
                }
            }
        }

        states: [
            State {
                name: "pressed"
                when: control.pressed
                PropertyChanges {
                    target: symbolBgRect
                    color: "#407FD4EC"
                    opacity: 1.0
                }
            },
            State {
                name: "disabled"
                when: !control.enabled
                PropertyChanges {
                    target: symbolBgRect
                    opacity: 0.35
                }
            }
        ]
    }

    modeKeyPanel: KeyPanel {
        id: modeKeyPanel
        Item {
            id: modeKeyBackground
            anchors.fill: modeKeyPanel
            anchors.margins: keyBackgroundMargin

            Rectangle {
                id: modeBgRect
                anchors.fill: parent
                radius: 10
                color: control && control.highlighted ? highlightedKeyBackgroundColor : normalKeyBackgroundColor
                opacity: control && control.highlighted ? highlightedKeyBackgroundOpacity : normalKeyBackgroundOpacity
                border.width: 1
                border.color: control && control.pressed ? "#7FD4EC" : "#28FFFFFF"
            }

            Text {
                id: modeKeyText
                text: control.displayText
                color: control && control.pressed ? "#7FD4EC" : keyTextColor
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                anchors.fill: parent
                anchors.margins: keyContentMargin
                font {
                    family: fontFamily
                    weight: Font.Medium
                    pixelSize: Math.max(12, Math.round(56 * scaleHint))
                    capitalization: Font.AllUppercase
                }
            }

            Rectangle {
                id: modeKeyIndicator
                implicitHeight: Math.max(4, parent.height * 0.08)
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: parent.width * 0.35
                anchors.rightMargin: parent.width * 0.35
                anchors.bottomMargin: parent.height * 0.12
                color: modeKeyAccentColor
                radius: 3
                visible: control.mode
            }
        }

        states: [
            State {
                name: "pressed"
                when: control.pressed
                PropertyChanges {
                    target: modeBgRect
                    color: "#407FD4EC"
                    opacity: 1.0
                }
            },
            State {
                name: "disabled"
                when: !control.enabled
                PropertyChanges {
                    target: modeBgRect
                    opacity: 0.35
                }
            }
        ]
    }

    handwritingKeyPanel: KeyPanel {
        id: handwritingKeyPanel
        Item {
            id: hwrKeyBackground
            anchors.fill: handwritingKeyPanel
            anchors.margins: keyBackgroundMargin

            Rectangle {
                id: hwrBgRect
                anchors.fill: parent
                radius: 10
                color: control && control.highlighted ? highlightedKeyBackgroundColor : normalKeyBackgroundColor
                opacity: control && control.highlighted ? highlightedKeyBackgroundOpacity : normalKeyBackgroundOpacity
                border.width: 1
                border.color: control && control.pressed ? "#7FD4EC" : "#28FFFFFF"
            }

            Image {
                id: hwrKeyIcon
                anchors.centerIn: parent
                width: Math.max(16, Math.round(92 * keyIconScale))
                height: width
                sourceSize.width: Math.max(16, Math.round(width))
                sourceSize.height: Math.max(16, Math.round(height))
                smooth: true
                source: resourcePrefix + ((keyboard && keyboard.handwritingMode) ? "textmode.svg" : "handwriting.svg")
                visible: false
            }

            MultiEffect {
                id: hwrIconEffect
                source: hwrKeyIcon
                anchors.fill: hwrKeyIcon
                colorization: 1
                colorizationColor: vkeyboardStyle.textOnPrimaryColor
                antialiasing: true
            }
        }
    }

    characterPreviewMargin: 4
    characterPreviewDelegate: Item {
        id: characterPreview
        property string text
        property string flickLeft
        property string flickTop
        property string flickRight
        property string flickBottom
        readonly property bool flickKeysSet: flickLeft || flickTop || flickRight || flickBottom
        readonly property bool flickKeysVisible: text && flickKeysSet && text !== flickLeft && text !== flickTop && text !== flickRight && text !== flickBottom
        Rectangle {
            id: characterPreviewBackground
            anchors.fill: parent
            color: popupBackgroundColor
            border.width: 1
            border.color: "#7FD4EC"
            radius: 10
            readonly property int largeTextHeight: Math.round(height / 3 * 2)
            readonly property int smallTextHeight: Math.round(height / 3)
            readonly property int smallTextMargin: Math.round(4 * scaleHint)
            Text {
                id: characterPreviewText
                color: "#7FD4EC"
                text: characterPreview.text
                fontSizeMode: Text.VerticalFit
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                height: characterPreviewBackground.largeTextHeight
                font {
                    family: fontFamily
                    weight: Font.Bold
                    pixelSize: Math.max(14, Math.round(80 * scaleHint))
                }
            }
            Text {
                color: popupTextColor
                text: characterPreview.flickLeft
                visible: characterPreview.flickKeysVisible
                opacity: 0.85
                anchors.left: parent.left
                anchors.leftMargin: characterPreviewBackground.smallTextMargin
                anchors.verticalCenter: parent.verticalCenter
                font { family: fontFamily; pixelSize: Math.max(10, Math.round(56 * scaleHint)) }
            }
            Text {
                color: popupTextColor
                text: characterPreview.flickTop
                visible: characterPreview.flickKeysVisible
                opacity: 0.85
                anchors.top: parent.top
                anchors.topMargin: characterPreviewBackground.smallTextMargin
                anchors.horizontalCenter: parent.horizontalCenter
                font { family: fontFamily; pixelSize: Math.max(10, Math.round(56 * scaleHint)) }
            }
            Text {
                color: popupTextColor
                text: characterPreview.flickRight
                visible: characterPreview.flickKeysVisible
                opacity: 0.85
                anchors.right: parent.right
                anchors.rightMargin: characterPreviewBackground.smallTextMargin
                anchors.verticalCenter: parent.verticalCenter
                font { family: fontFamily; pixelSize: Math.max(10, Math.round(56 * scaleHint)) }
            }
            Text {
                color: popupTextColor
                text: characterPreview.flickBottom
                visible: characterPreview.flickKeysVisible
                opacity: 0.85
                anchors.bottom: parent.bottom
                anchors.bottomMargin: characterPreviewBackground.smallTextMargin
                anchors.horizontalCenter: parent.horizontalCenter
                font { family: fontFamily; pixelSize: Math.max(10, Math.round(56 * scaleHint)) }
            }
        }
    }

    alternateKeysListItemWidth: Math.round(120 * scaleHint)
    alternateKeysListItemHeight: Math.round(170 * scaleHint)
    alternateKeysListDelegate: Item {
        id: alternateKeysListItem
        width: alternateKeysListItemWidth
        height: alternateKeysListItemHeight
        Text {
            id: listItemText
            text: model.text
            color: alternateKeysListItem.ListView.isCurrentItem ? "#7FD4EC" : popupTextColor
            opacity: alternateKeysListItem.ListView.isCurrentItem ? 1.0 : 0.8
            font {
                family: fontFamily
                weight: Font.Medium
                pixelSize: Math.max(12, Math.round(58 * scaleHint))
            }
            anchors.centerIn: parent
        }
    }
    alternateKeysListHighlight: Rectangle {
        color: popupHighlightColor
        border.width: 1
        border.color: "#7FD4EC"
        radius: 8
    }
    alternateKeysListBackground: Item {
        Rectangle {
            readonly property real margin: Math.round(16 * scaleHint)
            x: -margin
            y: -margin
            width: parent.width + 2 * margin
            height: parent.height + 2 * margin
            radius: 12
            color: popupBackgroundColor
            border {
                width: 1
                color: popupBorderColor
            }
        }
    }

    selectionListHeight: Math.round(85 * scaleHint)
    selectionListDelegate: SelectionListItem {
        id: selectionListItem
        width: Math.round(selectionListLabel.width + selectionListLabel.anchors.leftMargin * 2)
        Text {
            id: selectionListLabel
            anchors.left: parent.left
            anchors.leftMargin: Math.round((compactSelectionList ? 50 : 140) * scaleHint)
            anchors.verticalCenter: parent.verticalCenter
            text: decorateText(display, wordCompletionLength)
            color: selectionListItem.ListView.isCurrentItem ? "#7FD4EC" : selectionListTextColor
            opacity: selectionListItem.ListView.isCurrentItem ? 1.0 : 0.85
            font {
                family: fontFamily
                weight: Font.Normal
                pixelSize: Math.max(11, Math.round(44 * scaleHint))
            }
            function decorateText(text, wordCompletionLength) {
                if (wordCompletionLength > 0) {
                    return text.slice(0, -wordCompletionLength) + '<u>' + text.slice(-wordCompletionLength) + '</u>';
                }
                return text;
            }
        }
        Rectangle {
            id: selectionListSeparator
            width: Math.max(2, Math.round(3 * scaleHint))
            height: Math.round(36 * scaleHint)
            radius: 2
            color: selectionListSeparatorColor
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.left
        }
    }
    selectionListBackground: Rectangle {
        color: selectionListBackgroundColor
        opacity: 0.0
    }
    selectionListAdd: Transition {
        NumberAnimation { property: "y"; from: wordCandidateView.height; duration: 200 }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
    }
    selectionListRemove: Transition {
        NumberAnimation { property: "y"; to: -wordCandidateView.height; duration: 200 }
        NumberAnimation { property: "opacity"; to: 0; duration: 200 }
    }

    navigationHighlight: Rectangle {
        color: "transparent"
        border.color: navigationHighlightColor
        border.width: 4
        radius: 10
    }

    traceInputKeyPanelDelegate: TraceInputKeyPanel {
        id: traceInputKeyPanel
        traceMargins: keyBackgroundMargin
        Rectangle {
            id: traceInputKeyPanelBackground
            radius: 10
            anchors.fill: traceInputKeyPanel
            anchors.margins: keyBackgroundMargin
            color: normalKeyBackgroundColor
            opacity: normalKeyBackgroundOpacity
        }
        Canvas {
            id: traceInputKeyGuideLines
            anchors.fill: traceInputKeyPanelBackground
            opacity: 0.15
            onPaint: {
                var ctx = getContext("2d");
                ctx.lineWidth = 1;
                ctx.strokeStyle = "#7FD4EC";
                ctx.clearRect(0, 0, width, height);
            }
        }
    }

    traceCanvasDelegate: TraceCanvas {
        id: traceCanvas
        onAvailableChanged: {
            if (!available)
                return;
            var ctx = getContext("2d");
            ctx.lineWidth = Math.max(2, Math.round(8 * scaleHint));
            ctx.strokeStyle = "#7FD4EC";
            ctx.lineCap = "round";
            ctx.fillStyle = ctx.strokeStyle;
        }
        autoDestroyDelay: 800
        onTraceChanged: if (trace === null)
            opacity = 0
        Behavior on opacity {
            enabled: vkeyboardStyle.animationsEnabled
            PropertyAnimation { easing.type: Easing.OutCubic; duration: 150 }
        }
    }

    popupListDelegate: SelectionListItem {
        id: popupListItem
        property real cursorAnchor: popupListLabel.x + popupListLabel.width
        width: popupListLabel.width + popupListLabel.anchors.leftMargin * 2
        height: popupListLabel.height + popupListLabel.anchors.topMargin * 2
        Text {
            id: popupListLabel
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.leftMargin: popupListLabel.height / 2
            anchors.topMargin: popupListLabel.height / 3
            text: decorateText(display, wordCompletionLength)
            color: popupListItem.ListView.isCurrentItem ? "#7FD4EC" : popupTextColor
            font {
                family: fontFamily
                weight: Font.Normal
                pixelSize: Math.max(18, Math.round(Qt.inputMethod.cursorRectangle.height * 0.8))
            }
            function decorateText(text, wordCompletionLength) {
                if (wordCompletionLength > 0) {
                    return text.slice(0, -wordCompletionLength) + '<u>' + text.slice(-wordCompletionLength) + '</u>';
                }
                return text;
            }
        }
    }

    popupListBackground: Item {
        Rectangle {
            width: parent.width
            height: parent.height
            color: popupBackgroundColor
            radius: 10
            border { width: 1; color: popupBorderColor }
        }
    }

    popupListAdd: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1.0; duration: 200 }
    }

    popupListRemove: Transition {
        NumberAnimation { property: "opacity"; to: 0; duration: 200 }
    }

    languagePopupListEnabled: true

    languageListDelegate: SelectionListItem {
        id: languageListItem
        width: Math.round(languageNameTextMetrics.width * 17)
        height: Math.round(languageNameTextMetrics.height + languageListLabel.anchors.topMargin + languageListLabel.anchors.bottomMargin)
        Text {
            id: languageListLabel
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.leftMargin: languageNameTextMetrics.height / 2
            anchors.rightMargin: anchors.leftMargin
            anchors.topMargin: languageNameTextMetrics.height / 3
            anchors.bottomMargin: anchors.topMargin
            text: languageNameFormatter.elidedText
            color: languageListItem.ListView.isCurrentItem ? "#7FD4EC" : popupTextColor
            font { family: fontFamily; weight: Font.Normal; pixelSize: Math.max(11, Math.round(44 * scaleHint)) }
        }
        TextMetrics {
            id: languageNameTextMetrics
            font { family: fontFamily; weight: Font.Normal; pixelSize: Math.max(11, Math.round(44 * scaleHint)) }
            text: "X"
        }
        TextMetrics {
            id: languageNameFormatter
            font { family: fontFamily; weight: Font.Normal; pixelSize: Math.max(11, Math.round(44 * scaleHint)) }
            elide: Text.ElideRight
            elideWidth: languageListItem.width - languageListLabel.anchors.leftMargin - languageListLabel.anchors.rightMargin
            text: displayName
        }
    }

    languageListHighlight: Rectangle {
        color: popupHighlightColor
        border.width: 1
        border.color: "#7FD4EC"
        radius: 8
    }

    languageListBackground: Rectangle {
        color: popupBackgroundColor
        radius: 12
        border { width: 1; color: popupBorderColor }
    }

    languageListAdd: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1.0; duration: 200 }
    }

    languageListRemove: Transition {
        NumberAnimation { property: "opacity"; to: 0; duration: 200 }
    }

    selectionHandle: Image {
        sourceSize.width: 20
        sourceSize.height: 24
        source: resourcePrefix + "selectionhandle.svg"

        MultiEffect {
            source: parent
            anchors.fill: parent
            colorization: 1
            colorizationColor: "#7FD4EC"
        }
    }

    fullScreenInputContainerBackground: Rectangle { color: "#121214" }
    fullScreenInputBackground: Rectangle { color: "#121214" }
    fullScreenInputMargins: Math.round(15 * scaleHint)
    fullScreenInputPadding: Math.round(30 * scaleHint)
    fullScreenInputCursor: Rectangle { width: 2; color: "#7FD4EC"; visible: parent.blinkStatus }
    fullScreenInputFont.pixelSize: Math.max(14, Math.round(58 * scaleHint))

    functionPopupListDelegate: Item {
        id: functionPopupListItem
        readonly property real iconMargin: Math.round(36 * scaleHint)
        readonly property real iconWidth: Math.max(16, Math.round(120 * keyIconScale))
        readonly property real iconHeight: Math.max(16, Math.round(120 * keyIconScale))
        width: iconWidth + 2 * iconMargin
        height: iconHeight + 2 * iconMargin
        Image {
            id: functionIcon
            anchors.centerIn: parent
            width: iconHeight
            height: iconHeight
            sourceSize.width: Math.max(16, Math.round(width))
            sourceSize.height: Math.max(16, Math.round(height))
            smooth: true
            source: {
                switch (keyboardFunction) {
                case QtVirtualKeyboard.KeyboardFunction.HideInputPanel:
                    return resourcePrefix + "hidekeyboard.svg";
                case QtVirtualKeyboard.KeyboardFunction.ChangeLanguage:
                    return resourcePrefix + "language.svg";
                case QtVirtualKeyboard.KeyboardFunction.ToggleHandwritingMode:
                    return resourcePrefix + (keyboard && keyboard.handwritingMode ? "textmode.svg" : "handwriting.svg");
                }
            }
            visible: false
        }
        MultiEffect {
            id: functionIconEffect
            source: functionIcon
            anchors.fill: functionIcon
            colorization: 1
            colorizationColor: "#7FD4EC"
            antialiasing: true
        }
    }

    functionPopupListBackground: Item {
        Rectangle {
            readonly property real backgroundMargin: Math.round(16 * scaleHint)
            x: -backgroundMargin
            y: -backgroundMargin
            width: parent.width + 2 * backgroundMargin
            height: parent.height + 2 * backgroundMargin
            radius: 12
            color: popupBackgroundColor
            border { width: 1; color: popupBorderColor }
        }
    }

    functionPopupListHighlight: Rectangle {
        color: popupHighlightColor
        border.width: 1
        border.color: "#7FD4EC"
        radius: 8
    }
}