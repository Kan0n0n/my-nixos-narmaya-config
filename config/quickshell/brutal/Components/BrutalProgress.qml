import QtQuick
import Quickshell.Widgets
import qs.Config

/// Horizontal meter: bordered track, flat pastel fill, no gradient.
BrutalBox {
    id: root

    /// 0.0 - 1.0
    property real value: 0
    readonly property real clamped: Math.max(0, Math.min(1, root.value))
    property color fillColor: Theme.color.salmon
    property int thickness: 14

    radius: Theme.radius.pill
    color: Theme.color.base
    shadowed: false
    implicitHeight: root.thickness

    ClippingRectangle {
        id: trackClip

        anchors.fill: parent
        anchors.margins: Theme.border.width
        radius: Math.max(0, Math.min(root.radius - Theme.border.width, Math.min(width, height) / 2))
        color: "transparent"

        Rectangle {
            anchors {
                left: parent.left
                top: parent.top
                bottom: parent.bottom
            }
            width: Math.max(0, parent.width * root.clamped)
            radius: trackClip.radius
            color: root.fillColor
            antialiasing: true

            Behavior on width { NumberAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.curve } }
        }
    }
}
