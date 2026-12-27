import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.Config
import qs.Components
import qs.Services

/**
 * The top bar: one unified square bar spanning the top edge with a full-width
 * bottom hard shadow strip, one instance per monitor.
 */
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar

        required property var modelData

        readonly property int sideMargin: Settings.data.bar.sideMargin
        readonly property int contentHeight: Math.max(
            Settings.data.bar.height, left.implicitHeight, centre.implicitHeight, right.implicitHeight)
        readonly property int barHeight: bar.contentHeight + Theme.border.width * 2
        readonly property int barBottom: bar.barHeight + Theme.shadow.sm

        readonly property int maxCenterWidth: Math.max(
            0,
            (bar.width > 0 ? bar.width : bar.modelData.width)
                - 2 * Math.max(left.width, right.width)
                - 2 * bar.sideMargin
                - Theme.space.md * 2
        )

        screen: bar.modelData
        color: "transparent"

        anchors {
            top: true
            left: true
            right: true
        }

        implicitHeight: bar.barBottom + Theme.space.xs

        // Preview mode reserves no space, so running the shell over a live
        // session doesn't shove every window down. Set BRUTALDOTS_PREVIEW=1.
        // Zone is set directly rather than via exclusionMode: assigning
        // exclusiveZone puts the surface back into Normal mode regardless.
        exclusiveZone: Env.preview ? 0 : bar.barBottom

        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "brutaldots-bar"

        // Publish where the bar ends so popups and menus below it clear both
        // the bar and its bottom shadow strip without re-deriving the height.
        Binding {
            target: ShellState
            property: "barBottom"
            value: bar.barBottom
        }

        Binding {
            target: ShellState
            property: "barClearance"
            value: bar.barBottom
        }

        BrutalBox {
            id: barBox

            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
            }
            height: bar.barHeight
            radius: 0
            color: Theme.color.crust
            border.width: Theme.border.width
            border.color: Theme.border.color
            shadowed: false

            Rectangle {
                anchors.fill: parent
                anchors.margins: Theme.border.width
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop {
                        position: 0.0
                        color: Theme.dark ? "#2B1E38" : "#F7D3E8"
                    }
                    GradientStop {
                        position: 0.55
                        color: Theme.dark ? "#20172B" : "#FCEBF4"
                    }
                    GradientStop {
                        position: 1.0
                        color: Theme.dark ? "#16101E" : "#FFFFFF"
                    }
                }
            }

            LeftIsland {
                id: left

                screenName: bar.modelData.name
                anchors {
                    left: parent.left
                    verticalCenter: parent.verticalCenter
                    leftMargin: bar.sideMargin
                }
            }

            CenterIsland {
                id: centre

                maxWidth: bar.maxCenterWidth
                anchors.centerIn: parent
            }

            RightIsland {
                id: right

                anchors {
                    right: parent.right
                    verticalCenter: parent.verticalCenter
                    rightMargin: bar.sideMargin
                }
            }
        }

        // Full-width bottom hard shadow strip so there is no bottom-left notch
        // or right-edge clip on a full-width square bar.
        Rectangle {
            anchors {
                top: barBox.bottom
                left: parent.left
                right: parent.right
            }
            height: Theme.shadow.sm
            color: Theme.shadow.color
        }
    }
}
