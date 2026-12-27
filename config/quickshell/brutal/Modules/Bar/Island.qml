import QtQuick
import QtQuick.Layouts
import qs.Config

/// One flat transparent segment inside the unified top bar.
Item {
    id: root

    property int hPadding: Theme.space.md
    property int vPadding: Theme.space.xs
    property int spacing: Theme.space.sm
    default property alias content: row.data

    /// Controls inside cast their own hard shadow down and to the right, and
    /// that shadow is drawn *outside* their bounds — so it never shows up in
    /// `row.implicitHeight`. Reserve it here so controls stay clear of the
    /// bar's top and bottom borders.
    readonly property int contentShadow: Theme.shadow.sm

    /// Whether the content in fact casts that shadow. False for a segment of
    /// flat things — text, glyphs, a tile with `shadowed: false` — which has
    /// nothing below the row to balance the nudge, and so just sits high.
    property bool contentShadowed: true

    /// `bar.height` is a floor rather than a fixed size: a taller row of
    /// controls grows the segment instead of being clipped by it.
    readonly property int neededHeight:
        row.implicitHeight + root.contentShadow + root.vPadding * 2

    readonly property int naturalWidth: row.implicitWidth + root.hPadding * 2

    implicitWidth: root.naturalWidth
    implicitHeight: Math.max(Settings.data.bar.height, root.neededHeight)

    /// Whether the segment as a whole is a button. Off by default: most
    /// segments are a tray of independent controls, not one target.
    property bool clickable: false
    signal clicked()

    // Behind the row (z: -1), so controls inside keep their own hit areas —
    // pressing next should skip a track, not open a panel. Anything the row
    // does not claim falls through to here.
    MouseArea {
        anchors.fill: parent
        z: -1
        enabled: root.clickable
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        // The shadow only falls downward, so dead-centre leaves a wider gap
        // above than below. Nudge up by half of it to even the two out — but
        // only where there is actually a shadow down there.
        anchors.verticalCenterOffset: root.contentShadowed
            ? -Math.round(root.contentShadow / 2)
            : 0
        spacing: root.spacing
    }
}
