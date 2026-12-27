import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.Config
import qs.Components
import qs.Services

/// Session actions, opened from the bar's power button.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win

        required property var modelData

        readonly property bool onFocusedMonitor: Hyprland.focusedMonitor
            ? Hyprland.focusedMonitor.name === win.modelData.name
            : true

        screen: win.modelData
        visible: ShellState.powerMenuOpen && win.onFocusedMonitor
        color: "transparent"

        property int selectedIndex: 0

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "brutaldots-power"

        readonly property var actions: [
            // Lock does both: the shell's own surface goes up immediately,
            // and logind is told so LockedHint and `loginctl` agree with it.
            { label: "Lock",     glyph: Icons.lock,    tint: Theme.color.blue,     cmd: "loginctl lock-session", lock: true },
            { label: "Suspend",  glyph: Icons.sleep,   tint: Theme.color.lavender, cmd: "systemctl suspend" },
            { label: "Log out",  glyph: Icons.logout,  tint: Theme.color.peach,    cmd: "hyprctl dispatch 'hl.dsp.exit()' || hyprctl dispatch exit" },
            { label: "Reboot",   glyph: Icons.restart, tint: Theme.color.coral,    cmd: "systemctl reboot" },
            { label: "Shutdown", glyph: Icons.power,   tint: Theme.color.red,      cmd: "systemctl poweroff" }
        ]

        function triggerAction(index: int): void {
            const act = win.actions[index];
            if (!act) return;
            ShellState.powerMenuOpen = false;
            if (act.lock === true) ShellState.locked = true;
            Quickshell.execDetached(["sh", "-c", act.cmd]);
        }

        onVisibleChanged: {
            if (win.visible) {
                win.selectedIndex = 0;
                focusScope.forceActiveFocus();
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.color.overlay

            MouseArea {
                anchors.fill: parent
                onClicked: ShellState.powerMenuOpen = false
            }
        }

        FocusScope {
            id: focusScope

            anchors.fill: parent
            focus: true

            Keys.onPressed: event => {
                switch (event.key) {
                case Qt.Key_Escape:
                    ShellState.powerMenuOpen = false;
                    event.accepted = true;
                    break;
                case Qt.Key_Up:
                    win.selectedIndex = (win.selectedIndex - 1 + win.actions.length) % win.actions.length;
                    event.accepted = true;
                    break;
                case Qt.Key_Down:
                    win.selectedIndex = (win.selectedIndex + 1) % win.actions.length;
                    event.accepted = true;
                    break;
                case Qt.Key_Return:
                case Qt.Key_Enter:
                    win.triggerAction(win.selectedIndex);
                    event.accepted = true;
                    break;
                }
            }

            ColumnLayout {
                anchors.centerIn: parent
                // Offset by half the shadow so the panel reads as centred
                // rather than sitting half a shadow to the left.
                anchors.horizontalCenterOffset: -Theme.shadow.lg / 2
                anchors.verticalCenterOffset: -Theme.shadow.lg / 2
                spacing: Theme.space.md

                scale: ShellState.powerMenuOpen ? 1 : 0.97
                Behavior on scale { NumberAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.curve } }

                BrutalBox {
                    Layout.alignment: Qt.AlignHCenter
                    color: Theme.color.pink
                    radius: Theme.radius.md
                    shadowOffset: Theme.shadow.md
                    implicitWidth: titleText.implicitWidth + Theme.space.xl * 2
                    implicitHeight: titleText.implicitHeight + Theme.space.sm * 2

                    MouseArea { anchors.fill: parent }

                    BrutalText {
                        id: titleText

                        anchors.centerIn: parent
                        text: "Narmaya's Power Menu"
                        font.pixelSize: Theme.font.size.xl
                        font.weight: Theme.font.weight.black
                        font.letterSpacing: 1
                    }
                }

                BrutalBox {
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: mainRow.implicitWidth + Theme.space.xl * 2
                    implicitHeight: mainRow.implicitHeight + Theme.space.xl * 2
                    color: Theme.color.mantle
                    radius: Theme.radius.xl
                    shadowOffset: Theme.shadow.lg

                    MouseArea { anchors.fill: parent }

                    RowLayout {
                        id: mainRow

                        anchors.centerIn: parent
                        spacing: Theme.space.xl

                        ColumnLayout {
                            Layout.alignment: Qt.AlignVCenter
                            spacing: Theme.space.md

                            Repeater {
                                model: win.actions

                                delegate: BrutalButton {
                                    id: action

                                    required property int index
                                    required property var modelData

                                    implicitWidth: 270
                                    implicitHeight: 52
                                    radius: Theme.radius.md
                                    shadowOffset: Theme.shadow.sm
                                    baseColor: action.index === win.selectedIndex
                                        ? action.modelData.tint
                                        : Theme.color.base
                                    hoverColor: action.modelData.tint

                                    onClicked: win.triggerAction(action.index)

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: Theme.space.lg
                                        anchors.rightMargin: Theme.space.lg
                                        spacing: Theme.space.md

                                        BrutalIcon {
                                            text: action.modelData.glyph
                                            font.pixelSize: Theme.font.icon.lg
                                        }

                                        BrutalText {
                                            Layout.fillWidth: true
                                            text: action.modelData.label
                                            font.pixelSize: Theme.font.size.lg
                                            font.weight: Theme.font.weight.bold
                                        }
                                    }
                                }
                            }
                        }

                        Image {
                            Layout.preferredWidth: 260
                            Layout.preferredHeight: 360
                            Layout.alignment: Qt.AlignVCenter
                            source: Qt.resolvedUrl("../../assets/narmaya-standee.png")
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                        }
                    }
                }
            }
        }
    }
}
