import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.Config
import qs.Components
import qs.Services

/// Center MPRIS + Cava capsule acting as a visual separator between the left
/// and right bar sections.
Island {
    id: root

    property int maxWidth: 420
    property bool cavaSubscribed: false

    readonly property bool showVisualizer: Settings.data.media.visualizer
    readonly property bool showTitle: root.maxWidth >= 284
    readonly property bool showCava: root.showVisualizer && root.maxWidth >= 200
    readonly property bool wantCava: root.visible && root.showCava
    readonly property int cavaBarCount: 10

    readonly property bool hasAudioSignal: {
        const src = Cava.values;
        if (!src) return false;
        for (let i = 0; i < src.length; i++) {
            if (src[i] > 0.02) return true;
        }
        return false;
    }

    readonly property var compactValues: {
        const src = Cava.values;
        const len = src ? src.length : 0;
        if (len === 0) return [];
        const out = [];
        for (let i = 0; i < root.cavaBarCount; i++) {
            const start = Math.floor(i * len / root.cavaBarCount);
            const end = Math.max(start + 1, Math.floor((i + 1) * len / root.cavaBarCount));
            let peak = 0;
            for (let j = start; j < end && j < len; j++) {
                const v = src[j];
                if (v > peak) peak = v;
            }
            out.push(peak);
        }
        return out;
    }

    function syncCava(): void {
        if (root.wantCava && !root.cavaSubscribed) {
            Cava.subscribe();
            root.cavaSubscribed = true;
        } else if (!root.wantCava && root.cavaSubscribed) {
            Cava.release();
            root.cavaSubscribed = false;
        }
    }

    visible: Settings.data.bar.showMedia && root.maxWidth >= 120
    implicitWidth: Math.min(root.naturalWidth, root.maxWidth)
    clip: true
    hPadding: Theme.space.md

    // Art tile, text, dividers, glyphs and bars — none cast a shadow, so the
    // island keeps the reserved height but skips the nudge that goes with it.
    contentShadowed: false

    // Clicking the capsule opens the MPRIS mini-player widget.
    clickable: true
    onClicked: ShellState.toggleMedia()

    onWantCavaChanged: root.syncCava()
    Component.onCompleted: root.syncCava()
    Component.onDestruction: {
        if (root.cavaSubscribed) {
            Cava.release();
            root.cavaSubscribed = false;
        }
    }

    // Album art, falling back to a flat accent tile with a note glyph.
    BrutalBox {
        implicitWidth: Theme.bar.control
        implicitHeight: Theme.bar.control
        radius: Theme.radius.xs
        shadowed: false
        color: Theme.color.lavender

        ClippingRectangle {
            anchors.fill: parent
            anchors.margins: Theme.border.width
            radius: Math.max(0, Theme.radius.xs - Theme.border.width)
            color: "transparent"

            Image {
                id: artImage
                anchors.fill: parent
                source: Players.hasPlayer ? Players.artUrl : ""
                visible: Players.hasPlayer && Players.artUrl !== "" && status === Image.Ready
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
            }
        }

        BrutalIcon {
            anchors.centerIn: parent
            text: Icons.music
            font.pixelSize: Theme.font.icon.xs
            visible: !Players.hasPlayer || Players.artUrl === "" || artImage.status !== Image.Ready
        }
    }

    BrutalText {
        visible: root.showTitle
        text: Players.hasPlayer ? (Players.title || "Media") : "Idle"
        dim: !Players.hasPlayer
        font.pixelSize: Theme.font.barSize.sm
        font.weight: Theme.font.weight.bold
        elide: Text.ElideRight
        Layout.maximumWidth: Math.max(0, Math.min(140, root.maxWidth - 210))
        Layout.leftMargin: Theme.space.xs
    }

    BrutalDivider {
        vertical: true
        length: Theme.bar.control - 6
        Layout.leftMargin: Theme.space.xs
        Layout.rightMargin: Theme.space.xs
    }

    // Spread the transport out a touch: at this glyph size they read as one
    // smear otherwise.
    Item { implicitWidth: Theme.space.xs; implicitHeight: 1 }

    Repeater {
        model: [
            { glyph: Icons.previous, action: () => Players.previous() },
            { glyph: Players.isPlaying ? Icons.pause : Icons.play, action: () => Players.playPause() },
            { glyph: Icons.next, action: () => Players.next() }
        ]

        delegate: BrutalIcon {
            required property var modelData

            text: modelData.glyph
            font.pixelSize: Theme.font.barSize.xl
            opacity: !Players.hasPlayer ? 0.35 : (hover.containsMouse ? 1 : 0.75)

            Behavior on opacity { NumberAnimation { duration: Theme.anim.fast } }

            MouseArea {
                id: hover
                anchors.fill: parent
                // Transport glyphs are narrow, and a near-miss that opens the
                // mini player instead of skipping a track is a bad surprise —
                // so the hit area is deliberately wider than the glyph.
                anchors.margins: -6
                enabled: Players.hasPlayer
                hoverEnabled: true
                cursorShape: Players.hasPlayer ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: if (Players.hasPlayer) parent.modelData.action()
            }
        }
    }

    BrutalDivider {
        visible: root.showCava
        vertical: true
        length: Theme.bar.control - 6
        Layout.leftMargin: Theme.space.xs
        Layout.rightMargin: Theme.space.xs
    }

    Item {
        visible: root.showCava
        implicitWidth: 68
        implicitHeight: Theme.bar.control - 6

        BrutalBars {
            anchors.fill: parent
            values: root.compactValues
            count: root.cavaBarCount
            gap: 2
            barColor: (Players.isPlaying || root.hasAudioSignal)
                ? Theme.color.salmon
                : Theme.color.subtext
        }
    }
}
