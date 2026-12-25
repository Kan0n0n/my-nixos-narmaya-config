import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: config.bg || "#1b1423"

    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string errorMessage: ""
    property date now: new Date()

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

    // Left-aligned clock + login form (inspired by minimalist side-panel greeters)
    Column {
        id: loginColumn
        width: 310
        anchors.left: parent.left
        anchors.leftMargin: Math.max(72, parent.width * 0.085)
        anchors.verticalCenter: parent.verticalCenter
        spacing: 14

        // Big Clock
        Text {
            text: Qt.formatTime(root.now, "HH:mm")
            color: config.color || "#f3e6f7"
            font.family: config.font || "JetBrainsMono Nerd Font"
            font.pixelSize: 64
            font.bold: true
            anchors.horizontalCenter: parent.horizontalCenter
        }

        // Date
        Text {
            text: Qt.formatDate(root.now, "dddd d")
            color: config.accent || "#f7b2db"
            font.family: config.font || "JetBrainsMono Nerd Font"
            font.pixelSize: 16
            font.bold: false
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
            border.color: userInput.activeFocus ? (config.primary || "#e88fc4") : (config.border || "#4e3c5f")

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 10

                Text {
                    text: "󰀄"
                    color: config.accent || "#f7b2db"
                    font.family: config.font || "JetBrainsMono Nerd Font"
                    font.pixelSize: 15
                }

                TextInput {
                    id: userInput
                    Layout.fillWidth: true
                    text: userModel.lastUser || ""
                    color: config.color || "#f3e6f7"
                    font.family: config.font || "JetBrainsMono Nerd Font"
                    font.pixelSize: 13
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignHCenter
                    selectionColor: config.primary || "#e88fc4"
                    selectedTextColor: config.bg || "#1b1423"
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
            border.color: passwordInput.activeFocus ? (config.primary || "#e88fc4") : (config.border || "#4e3c5f")

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 10

                Text {
                    text: "󰌾"
                    color: config.accent || "#f7b2db"
                    font.family: config.font || "JetBrainsMono Nerd Font"
                    font.pixelSize: 15
                }

                TextInput {
                    id: passwordInput
                    Layout.fillWidth: true
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    color: config.color || "#f3e6f7"
                    font.family: config.font || "JetBrainsMono Nerd Font"
                    font.pixelSize: 14
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: TextInput.AlignHCenter
                    selectionColor: config.primary || "#e88fc4"
                    selectedTextColor: config.bg || "#1b1423"
                    clip: true
                    focus: true
                    KeyNavigation.backtab: userInput
                    KeyNavigation.tab: loginButton
                    Keys.onReturnPressed: sddm.login(userInput.text, passwordInput.text, root.sessionIndex)
                    Keys.onEnterPressed: sddm.login(userInput.text, passwordInput.text, root.sessionIndex)
                }
            }
        }

        // Solid pink Login pill
        Rectangle {
            id: loginButton
            width: parent.width
            height: 40
            radius: 20
            color: loginArea.containsMouse ? (config.primary || "#e88fc4") : (config.accent || "#f7b2db")
            activeFocusOnTab: true

            Text {
                anchors.centerIn: parent
                text: "Login"
                color: config.bg || "#1b1423"
                font.family: config.font || "JetBrainsMono Nerd Font"
                font.pixelSize: 13
                font.bold: true
            }

            MouseArea {
                id: loginArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: sddm.login(userInput.text, passwordInput.text, root.sessionIndex)
            }

            Keys.onReturnPressed: sddm.login(userInput.text, passwordInput.text, root.sessionIndex)
            Keys.onEnterPressed: sddm.login(userInput.text, passwordInput.text, root.sessionIndex)
        }

        // Error feedback
        Text {
            text: root.errorMessage
            visible: root.errorMessage.length > 0
            color: config.error || "#ff6e9c"
            font.family: config.font || "JetBrainsMono Nerd Font"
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
            color: config.muted || "#a98fc2"
            font.family: config.font || "JetBrainsMono Nerd Font"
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
                color: rebootMouse.containsMouse ? (config.accent || "#f7b2db") : (config.muted || "#a98fc2")
                font.family: config.font || "JetBrainsMono Nerd Font"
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
                color: config.border || "#4e3c5f"
                font.pixelSize: 11
            }

            Text {
                text: "Shutdown"
                color: powerMouse.containsMouse ? (config.error || "#ff6e9c") : (config.muted || "#a98fc2")
                font.family: config.font || "JetBrainsMono Nerd Font"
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
