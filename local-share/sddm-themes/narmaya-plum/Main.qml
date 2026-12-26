import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080

    readonly property color colBg: config.bg || "#1b1423"
    readonly property color colFg: config.color || "#f3e6f7"
    readonly property color colAccent: config.accent || "#f7b2db"
    readonly property color colPrimary: config.primary || "#e88fc4"
    readonly property color colBorder: config.border || "#4e3c5f"
    readonly property color colMuted: config.muted || "#a98fc2"
    readonly property color colError: config.error || "#ff6e9c"
    readonly property string uiFont: config.font || "JetBrainsMono Nerd Font"

    color: colBg

    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string errorMessage: ""
    property date now: new Date()

    function attemptLogin() {
        sddm.login(userInput.text, passwordInput.text, root.sessionIndex)
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.errorMessage = "Incorrect password — try again"
            passwordInput.text = ""
            passwordInput.forceActiveFocus()
        }
        function onLoginSucceeded() {
            root.errorMessage = ""
        }
    }

    // Background wallpaper
    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.background || "background.jpg"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    // Subtle dark-plum vignette on the left for crisp text & input contrast
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#c81b1423" }
            GradientStop { position: 0.36; color: "#781b1423" }
            GradientStop { position: 0.65; color: "#141b1423" }
            GradientStop { position: 1.0; color: "#001b1423" }
        }
    }

    // Left-aligned clock + login form
    Column {
        id: loginColumn
        width: 310
        anchors.left: parent.left
        anchors.leftMargin: Math.max(72, parent.width * 0.085)
        anchors.verticalCenter: parent.verticalCenter
        spacing: 14

        Text {
            text: Qt.formatTime(root.now, "HH:mm")
            color: root.colFg
            font.family: root.uiFont
            font.pixelSize: 64
            font.bold: true
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Text {
            text: Qt.formatDate(root.now, "dddd d")
            color: root.colAccent
            font.family: root.uiFont
            font.pixelSize: 16
            anchors.horizontalCenter: parent.horizontalCenter
            bottomPadding: 28
        }

        // Username pill
        Rectangle {
            width: parent.width
            height: 40
            radius: 20
            color: "#b01b1423"
            border.width: 1
            border.color: userInput.activeFocus ? root.colPrimary : root.colBorder

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 10

                Text {
                    text: "󰀄"
                    color: root.colAccent
                    font.family: root.uiFont
                    font.pixelSize: 15
                }

                TextInput {
                    id: userInput
                    Layout.fillWidth: true
                    text: userModel.lastUser || ""
                    color: root.colFg
                    font.family: root.uiFont
                    font.pixelSize: 13
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignHCenter
                    selectionColor: root.colPrimary
                    selectedTextColor: root.colBg
                    clip: true
                    KeyNavigation.tab: passwordInput
                    Keys.onReturnPressed: passwordInput.forceActiveFocus()
                    Keys.onEnterPressed: passwordInput.forceActiveFocus()
                }
            }
        }

        // Password pill
        Rectangle {
            width: parent.width
            height: 40
            radius: 20
            color: "#b01b1423"
            border.width: 1
            border.color: passwordInput.activeFocus ? root.colPrimary : root.colBorder

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 10

                Text {
                    text: "󰌾"
                    color: root.colAccent
                    font.family: root.uiFont
                    font.pixelSize: 15
                }

                TextInput {
                    id: passwordInput
                    Layout.fillWidth: true
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    color: root.colFg
                    font.family: root.uiFont
                    font.pixelSize: 14
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignHCenter
                    selectionColor: root.colPrimary
                    selectedTextColor: root.colBg
                    clip: true
                    focus: true
                    KeyNavigation.backtab: userInput
                    KeyNavigation.tab: loginButton
                    Keys.onReturnPressed: root.attemptLogin()
                    Keys.onEnterPressed: root.attemptLogin()
                }
            }
        }

        // Solid pink Login pill
        Rectangle {
            id: loginButton
            width: parent.width
            height: 40
            radius: 20
            color: loginArea.containsMouse ? root.colPrimary : root.colAccent
            activeFocusOnTab: true

            Text {
                anchors.centerIn: parent
                text: "Login"
                color: root.colBg
                font.family: root.uiFont
                font.pixelSize: 13
                font.bold: true
            }

            MouseArea {
                id: loginArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.attemptLogin()
            }

            Keys.onReturnPressed: root.attemptLogin()
            Keys.onEnterPressed: root.attemptLogin()
        }

        Text {
            text: root.errorMessage
            visible: root.errorMessage.length > 0
            color: root.colError
            font.family: root.uiFont
            font.pixelSize: 11
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    // Minimal bottom-left session + power hint
    Column {
        anchors.left: loginColumn.left
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28
        width: loginColumn.width
        spacing: 6

        Text {
            id: sessionLabel
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Session (" + (sessionModel.data(sessionModel.index(root.sessionIndex, 0), Qt.DisplayRole) || "Hyprland") + ")"
            color: root.colMuted
            font.family: root.uiFont
            font.pixelSize: 11

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (sessionModel.rowCount() > 0) {
                        root.sessionIndex = (root.sessionIndex + 1) % sessionModel.rowCount()
                    }
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 16

            Text {
                text: "Reboot"
                color: rebootMouse.containsMouse ? root.colAccent : root.colMuted
                font.family: root.uiFont
                font.pixelSize: 11
                MouseArea {
                    id: rebootMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.reboot()
                }
            }

            Text {
                text: "·"
                color: root.colBorder
                font.pixelSize: 11
            }

            Text {
                text: "Shutdown"
                color: powerMouse.containsMouse ? root.colError : root.colMuted
                font.family: root.uiFont
                font.pixelSize: 11
                MouseArea {
                    id: powerMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.powerOff()
                }
            }
        }
    }

    Component.onCompleted: {
        if (userInput.text.length > 0) {
            passwordInput.forceActiveFocus()
        } else {
            userInput.forceActiveFocus()
        }
    }
}
