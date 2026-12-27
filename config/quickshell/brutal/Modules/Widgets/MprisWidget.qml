import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.Config
import qs.Components
import qs.Services

/// Dedicated always-visible MPRIS control widget for the desktop Widgets layer.
BrutalCard {
    id: root

    padding: Theme.space.lg
    showDivider: false
    visible: true

    // ── Header ─────────────────────────────────────────────────────────────
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.space.sm

        BrutalIcon {
            text: Icons.music
            font.pixelSize: Theme.font.size.md
        }

        BrutalText {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            elide: Text.ElideRight
            font.pixelSize: Theme.font.size.md
            font.weight: Theme.font.weight.bold
            text: (Players.hasPlayer && Players.active?.identity)
                ? Players.active.identity : "Media"
        }

        BrutalPill {
            text: Players.isPlaying ? "PLAYING" : (Players.hasPlayer ? "PAUSED" : "IDLE")
            color: Players.isPlaying ? Theme.color.mint
                : (Players.hasPlayer ? Theme.color.peach : Theme.color.base)
            fontSize: Theme.font.size.xs
            hPadding: Theme.space.sm
        }
    }

    // ── Player switcher ────────────────────────────────────────────────────
    ListView {
        Layout.fillWidth: true
        Layout.preferredHeight: 28
        visible: Players.all.length > 1

        orientation: ListView.Horizontal
        spacing: Theme.space.xs
        clip: true
        model: Players.all
        boundsBehavior: Flickable.StopAtBounds

        delegate: BrutalButton {
            id: chip

            required property var modelData

            readonly property bool current: chip.modelData === Players.active

            implicitWidth: chipRow.implicitWidth + Theme.space.md * 2
            implicitHeight: 24
            radius: Theme.radius.pill
            shadowOffset: Theme.shadow.sm
            shadowed: chip.current
            baseColor: chip.current ? Theme.color.lavender : Theme.color.base

            onClicked: Players.select(chip.modelData)

            RowLayout {
                id: chipRow

                anchors.centerIn: parent
                spacing: Theme.space.xs

                Rectangle {
                    visible: chip.modelData.isPlaying
                    implicitWidth: 6
                    implicitHeight: 6
                    radius: 3
                    color: chip.onColor
                    antialiasing: true
                }

                BrutalText {
                    text: chip.modelData.identity
                    font.pixelSize: Theme.font.size.xs
                    font.weight: Theme.font.weight.bold
                }
            }
        }
    }

    // ── Art + track info + dotted seek bar ─────────────────────────────────
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.space.md

        BrutalBox {
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: 72
            implicitHeight: 72
            radius: Theme.radius.md
            color: Theme.color.lavender
            shadowOffset: Theme.shadow.sm

            ClippingRectangle {
                anchors.fill: parent
                anchors.margins: Theme.border.width
                radius: Math.max(0, parent.radius - Theme.border.width)
                color: "transparent"

                Image {
                    id: artImg
                    anchors.fill: parent
                    source: Players.artUrl
                    visible: Players.artUrl !== "" && status === Image.Ready
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            BrutalIcon {
                anchors.centerIn: parent
                visible: !artImg.visible
                text: Icons.music
                font.pixelSize: 28
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: Theme.space.xs

            BrutalText {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                elide: Text.ElideRight
                text: Players.title || "No media playing"
                font.pixelSize: Theme.font.size.lg
                font.weight: Theme.font.weight.bold
                dim: !Players.hasPlayer
            }

            BrutalText {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                elide: Text.ElideRight
                text: Players.artist || "Open a media player to control playback"
                font.pixelSize: Theme.font.size.sm
                dim: true
            }

            BrutalWave {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.topMargin: Theme.space.xs
                dotSize: 7
                enabled: Players.hasPlayer
                interactive: Players.hasPlayer
                opacity: Players.hasPlayer ? 1 : 0.45
                progress: Players.progress
                onSeeked: f => Players.seek(f)
            }
        }
    }

    // ── Transport row ──────────────────────────────────────────────────────
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.space.sm

        BrutalText {
            text: Players.formatTime(Players.position)
            font.pixelSize: Theme.font.size.sm
            font.weight: Theme.font.weight.bold
            dim: !Players.hasPlayer
            Layout.preferredWidth: 42
        }

        Item { Layout.fillWidth: true }

        BrutalIconButton {
            icon: Icons.previous
            size: 30
            radius: Theme.radius.sm
            iconSize: Theme.font.size.md
            enabled: Players.hasPlayer
            opacity: Players.hasPlayer ? 1 : 0.45
            onClicked: Players.previous()
        }

        BrutalIconButton {
            icon: Players.isPlaying ? Icons.pause : Icons.play
            baseColor: Theme.color.salmon
            hoverColor: Theme.color.coral
            size: 36
            radius: Theme.radius.sm
            iconSize: Theme.font.size.lg
            enabled: Players.hasPlayer
            opacity: Players.hasPlayer ? 1 : 0.45
            onClicked: Players.playPause()
        }

        BrutalIconButton {
            icon: Icons.next
            size: 30
            radius: Theme.radius.sm
            iconSize: Theme.font.size.md
            enabled: Players.hasPlayer
            opacity: Players.hasPlayer ? 1 : 0.45
            onClicked: Players.next()
        }

        Item { Layout.fillWidth: true }

        BrutalText {
            text: Players.formatTime(Players.length)
            font.pixelSize: Theme.font.size.sm
            font.weight: Theme.font.weight.bold
            dim: !Players.hasPlayer
            horizontalAlignment: Text.AlignRight
            Layout.preferredWidth: 42
        }
    }
}
