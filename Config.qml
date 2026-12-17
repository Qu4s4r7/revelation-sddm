pragma Singleton
import QtQuick

QtObject {
    function numOr(val, fallback) {
        if (val === undefined || val === null || String(val) === "")
            return fallback;
        var n = Number(val);
        return isNaN(n) ? fallback : n;
    }

    function strOr(val, fallback) {
        if (val === undefined || val === null || String(val) === "")
            return fallback;
        return String(val);
    }

    function boolOr(val, fallback) {
        if (val === undefined || val === null || String(val) === "")
            return fallback;
        var s = String(val).toLowerCase();
        if (s === "true" || s === "1") return true;
        if (s === "false" || s === "0") return false;
        return fallback;
    }

    property real generalScale: numOr(config["scale"], 1.0)
    property bool enableAnimations: boolOr(config["enable-animations"], true)
    property string backgroundFillMode: strOr(config["background-fill-mode"], "fill")

    function automaticScale(devicePixelRatio) {
        return generalScale * (devicePixelRatio || 1.0);
    }

    function getIcon(iconName) {
        if (!iconName) return "";
        var clean = String(iconName);
        var hasExt = clean.indexOf(".") !== -1;
        return Qt.resolvedUrl("assets/icons/" + clean + (hasExt ? "" : ".svg"));
    }

    function getBackground(bgName) {
        if (!bgName) return Qt.resolvedUrl("assets/images/wall.png");
        var clean = String(bgName);
        if (clean.startsWith("/") || clean.startsWith("file://"))
            return clean;
        return Qt.resolvedUrl("assets/images/" + clean);
    }

    function getUserOption(_username, _option) {
        return null;
    }

    // LockScreen
    property bool lockScreenDisplay: boolOr(config["LockScreen/display"], false)
    property string lockScreenBackground: strOr(config["LockScreen/background"], "wall.png")
    property int lockScreenBlur: Math.round(numOr(config["LockScreen/blur"], 0))
    property real lockScreenBrightness: numOr(config["LockScreen/brightness"], 0.0)
    property real lockScreenSaturation: numOr(config["LockScreen/saturation"], 0.0)

    // LoginScreen
    property string loginScreenBackground: strOr(config["LoginScreen/background"], "wall.png")
    property int loginScreenBlur: Math.round(numOr(config["LoginScreen/blur"], 0))
    property real loginScreenBrightness: numOr(config["LoginScreen/brightness"], 0.0)
    property real loginScreenSaturation: numOr(config["LoginScreen/saturation"], 0.0)

    // LoginArea
    property string loginAreaPosition: strOr(config["LoginScreen.LoginArea/position"], "bottom")
    property int loginAreaMargin: Math.round(numOr(config["LoginScreen.LoginArea/margin"], 60))

    // Avatar
    property int avatarActiveSize: Math.round(numOr(config["LoginScreen.LoginArea.Avatar/active-size"], 60))
    property int avatarInactiveSize: Math.round(numOr(config["LoginScreen.LoginArea.Avatar/inactive-size"], 44))
    property real avatarInactiveOpacity: numOr(config["LoginScreen.LoginArea.Avatar/inactive-opacity"], 0.45)
    property int avatarActiveBorderSize: Math.round(numOr(config["LoginScreen.LoginArea.Avatar/active-border-size"], 0))
    property int avatarInactiveBorderSize: Math.round(numOr(config["LoginScreen.LoginArea.Avatar/inactive-border-size"], 0))
    property color avatarActiveBorderColor: strOr(config["LoginScreen.LoginArea.Avatar/active-border-color"], "#FFFFFF")
    property color avatarInactiveBorderColor: strOr(config["LoginScreen.LoginArea.Avatar/inactive-border-color"], "#FFFFFF")
    property bool avatarAlwaysActive: boolOr(config["LoginScreen.LoginArea.Avatar/always-active"], false)

    // Username
    property string usernameFontFamily: strOr(config["LoginScreen.LoginArea.Username/font-family"], "SF Pro Display, Inter, Noto Sans, sans-serif")
    property int usernameFontSize: Math.round(numOr(config["LoginScreen.LoginArea.Username/font-size"], 15))
    property int usernameFontWeight: Math.round(numOr(config["LoginScreen.LoginArea.Username/font-weight"], 600))
    property color usernameColor: strOr(config["LoginScreen.LoginArea.Username/color"], "#FFFFFF")
    property int usernameMargin: Math.round(numOr(config["LoginScreen.LoginArea.Username/margin"], 14))

    // PasswordInput
    property int passwordInputWidth: Math.round(numOr(config["LoginScreen.LoginArea.PasswordInput/width"], 196))
    property int passwordInputHeight: Math.round(numOr(config["LoginScreen.LoginArea.PasswordInput/height"], 30))
    property bool passwordInputDisplayIcon: boolOr(config["LoginScreen.LoginArea.PasswordInput/display-icon"], false)
    property string passwordInputFontFamily: strOr(config["LoginScreen.LoginArea.PasswordInput/font-family"], "SF Pro Display, Inter, Noto Sans, sans-serif")
    property int passwordInputFontSize: Math.round(numOr(config["LoginScreen.LoginArea.PasswordInput/font-size"], 16))
    property string passwordInputIcon: strOr(config["LoginScreen.LoginArea.PasswordInput/icon"], "key.svg")
    property int passwordInputIconSize: Math.round(numOr(config["LoginScreen.LoginArea.PasswordInput/icon-size"], 14))
    property color passwordInputContentColor: strOr(config["LoginScreen.LoginArea.PasswordInput/content-color"], "#FFFFFF")
    property color passwordInputBackgroundColor: strOr(config["LoginScreen.LoginArea.PasswordInput/background-color"], "#282826b4")
    property real passwordInputBackgroundOpacity: numOr(config["LoginScreen.LoginArea.PasswordInput/background-opacity"], 1.0)
    property int passwordInputBorderSize: Math.round(numOr(config["LoginScreen.LoginArea.PasswordInput/border-size"], 1))
    property color passwordInputBorderColor: strOr(config["LoginScreen.LoginArea.PasswordInput/border-color"], "#66FFFFFF")
    property int passwordInputBorderRadiusLeft: Math.round(numOr(config["LoginScreen.LoginArea.PasswordInput/border-radius-left"], 15))
    property int passwordInputBorderRadiusRight: Math.round(numOr(config["LoginScreen.LoginArea.PasswordInput/border-radius-right"], 15))
    property int passwordInputMarginTop: Math.round(numOr(config["LoginScreen.LoginArea.PasswordInput/margin-top"], 18))

    // LoginButton
    property color loginButtonBackgroundColor: strOr(config["LoginScreen.LoginArea.LoginButton/background-color"], "#4DFFFFFF")
    property real loginButtonBackgroundOpacity: numOr(config["LoginScreen.LoginArea.LoginButton/background-opacity"], 1.0)
    property color loginButtonActiveBackgroundColor: strOr(config["LoginScreen.LoginArea.LoginButton/active-background-color"], "#66FFFFFF")
    property real loginButtonActiveBackgroundOpacity: numOr(config["LoginScreen.LoginArea.LoginButton/active-background-opacity"], 1.0)
    property string loginButtonIcon: strOr(config["LoginScreen.LoginArea.LoginButton/icon"], "arrow-right.svg")
    property int loginButtonIconSize: Math.round(numOr(config["LoginScreen.LoginArea.LoginButton/icon-size"], 14))
    property color loginButtonContentColor: strOr(config["LoginScreen.LoginArea.LoginButton/content-color"], "#FFFFFF")
    property color loginButtonActiveContentColor: strOr(config["LoginScreen.LoginArea.LoginButton/active-content-color"], "#FFFFFF")
    property int loginButtonBorderSize: Math.round(numOr(config["LoginScreen.LoginArea.LoginButton/border-size"], 1))
    property color loginButtonBorderColor: strOr(config["LoginScreen.LoginArea.LoginButton/border-color"], "#66FFFFFF")
    property int loginButtonBorderRadiusLeft: Math.round(numOr(config["LoginScreen.LoginArea.LoginButton/border-radius-left"], 15))
    property int loginButtonBorderRadiusRight: Math.round(numOr(config["LoginScreen.LoginArea.LoginButton/border-radius-right"], 15))
    property int loginButtonMarginLeft: Math.round(numOr(config["LoginScreen.LoginArea.LoginButton/margin-left"], 6))
    property bool loginButtonShowTextIfNoPassword: boolOr(config["LoginScreen.LoginArea.LoginButton/show-text-if-no-password"], false)
    property bool loginButtonHideIfNotNeeded: boolOr(config["LoginScreen.LoginArea.LoginButton/hide-if-not-needed"], true)
    property string loginButtonFontFamily: strOr(config["LoginScreen.LoginArea.LoginButton/font-family"], "SF Pro Display, Inter, Noto Sans, sans-serif")
    property int loginButtonFontSize: Math.round(numOr(config["LoginScreen.LoginArea.LoginButton/font-size"], 13))
    property int loginButtonFontWeight: Math.round(numOr(config["LoginScreen.LoginArea.LoginButton/font-weight"], 500))

    // Spinner
    property bool spinnerDisplayText: boolOr(config["LoginScreen.LoginArea.Spinner/display-text"], false)
    property string spinnerText: strOr(config["LoginScreen.LoginArea.Spinner/text"], "Iniciando sesión...")
    property string spinnerFontFamily: strOr(config["LoginScreen.LoginArea.Spinner/font-family"], "SF Pro Display, Inter, Noto Sans, sans-serif")
    property int spinnerFontWeight: Math.round(numOr(config["LoginScreen.LoginArea.Spinner/font-weight"], 500))
    property int spinnerFontSize: Math.round(numOr(config["LoginScreen.LoginArea.Spinner/font-size"], 12))
    property int spinnerIconSize: Math.round(numOr(config["LoginScreen.LoginArea.Spinner/icon-size"], 22))
    property string spinnerIcon: strOr(config["LoginScreen.LoginArea.Spinner/icon"], "spinner.svg")
    property color spinnerColor: strOr(config["LoginScreen.LoginArea.Spinner/color"], "#FFFFFF")
    property int spinnerSpacing: Math.round(numOr(config["LoginScreen.LoginArea.Spinner/spacing"], 8))

    // WarningMessage
    property string warningMessageFontFamily: strOr(config["LoginScreen.LoginArea.WarningMessage/font-family"], "SF Pro Display, Inter, Noto Sans, sans-serif")
    property int warningMessageFontSize: Math.round(numOr(config["LoginScreen.LoginArea.WarningMessage/font-size"], 14))
    property int warningMessageFontWeight: Math.round(numOr(config["LoginScreen.LoginArea.WarningMessage/font-weight"], 400))
    property color warningMessageNormalColor: strOr(config["LoginScreen.LoginArea.WarningMessage/normal-color"], "#E6FFFFFF")
    property color warningMessageWarningColor: strOr(config["LoginScreen.LoginArea.WarningMessage/warning-color"], "#FFD166")
    property color warningMessageErrorColor: strOr(config["LoginScreen.LoginArea.WarningMessage/error-color"], "#FF7B72")
    property int warningMessageMarginTop: Math.round(numOr(config["LoginScreen.LoginArea.WarningMessage/margin-top"], 8))

    property bool tooltipsDisableLoginButton: false
    property bool virtualKeyboardStartHidden: true
    property string virtualKeyboardRestrictInput: "none"
}