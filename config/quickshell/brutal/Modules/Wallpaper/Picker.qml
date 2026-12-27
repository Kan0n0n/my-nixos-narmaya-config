import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Hyprland
import qs.Config
import qs.Components
import qs.Services

/**
 * Lighthouse-style wallpaper picker — large centered spotlight preview above a
 * horizontal filmstrip carousel, with search filtering and adaptive light/dark
 * Narmaya toggle.
 */
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win

        required property var modelData

        readonly property bool onFocusedMonitor: Hyprland.focusedMonitor
            ? Hyprland.focusedMonitor.name === win.modelData.name
            : true

        property string query: ""
        property int selected: 0

        readonly property list<string> results: {
            const needle = win.query.trim().toLowerCase();
            if (needle === "") return Wallpaper.available;
            return Wallpaper.available.filter(file =>
                Wallpaper.basename(file).toLowerCase().includes(needle));
        }

        readonly property string selectedFile: win.results.length > 0
            ? win.results[Math.min(win.selected, win.results.length - 1)]
            : ""

        screen: win.modelData
        visible: ShellState.wallpaperPickerOpen && win.onFocusedMonitor
        color: "transparent"

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "brutaldots-wallpaper-picker"

        function activate(): void {
            if (win.results.length === 0) return;
            Wallpaper.select(win.results[win.selected]);
            ShellState.closeWallpaperPicker();
        }

        function move(delta: int): void {
            const count = win.results.length;
            if (count === 0) return;
            win.selected = ((win.selected + delta) % count + count) % count;
            strip.positionViewAtIndex(win.selected, ListView.Center);
        }

        onQueryChanged: {
            win.selected = 0;
            strip.positionViewAtBeginning();
        }

        onVisibleChanged: {
            if (!win.visible) return;
            field.text = "";
            win.query = "";
            Wallpaper.rescan();
            const current = Wallpaper.available.indexOf(Wallpaper.path);
            win.selected = current >= 0 ? current : 0;
            strip.positionViewAtIndex(win.selected, ListView.Center);
            field.forceFocus();
        }

        // ── Scrim ──────────────────────────────────────────────────────────
        Rectangle {
            anchors.fill: parent
            color: Theme.color.overlay

            MouseArea {
                anchors.fill: parent
                onClicked: ShellState.closeWallpaperPicker()
            }
        }

        // ── Lighthouse Panel ───────────────────────────────────────────────
        BrutalBox {
            id: panel

            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -Theme.shadow.lg / 2

            implicitWidth: Math.min(980, win.width - Theme.space.xxl * 2)
            implicitHeight: Math.min(680, win.height - Theme.space.xxl * 2)

            color: Theme.color.mantle
            radius: Theme.radius.xl
            shadowOffset: Theme.shadow.lg

            scale: win.visible ? 1 : 0.97
            Behavior on scale { NumberAnimation { duration: Theme.anim.normal; easing.type: Theme.anim.curve } }

            MouseArea { anchors.fill: parent }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.space.lg
                spacing: Theme.space.md

                // ── Top Search & Adaptive Row ──────────────────────────────
                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.space.sm

                    BrutalBox {
                        implicitWidth: 34
                        implicitHeight: 34
                        radius: Theme.radius.md
                        color: Theme.color.pink
                        shadowOffset: Theme.shadow.sm

                        BrutalIcon {
                            anchors.centerIn: parent
                            text: Icons.image
                            font.pixelSize: Theme.font.size.lg
                        }
                    }

                    BrutalTextField {
                        id: field

                        Layout.fillWidth: true
                        placeholder: "Search wallpapers…"
                        acceptEmpty: true

                        onTextChanged: win.query = this.text
                        onAccepted: win.activate()

                        onKeyPressed: event => {
                            switch (event.key) {
                            case Qt.Key_Escape:
                                ShellState.closeWallpaperPicker();
                                event.accepted = true;
                                break;
                            case Qt.Key_Right:
                            case Qt.Key_Down:
                                win.move(1);
                                event.accepted = true;
                                break;
                            case Qt.Key_Left:
                            case Qt.Key_Up:
                                win.move(-1);
                                event.accepted = true;
                                break;
                            case Qt.Key_Backspace:
                                if (field.text === "" && (event.modifiers & Qt.ShiftModifier)) {
                                    Wallpaper.clear();
                                    ShellState.closeWallpaperPicker();
                                    event.accepted = true;
                                }
                                break;
                            }
                        }
                    }

                    // Adaptive Light/Dark Narmaya toggle button
                    BrutalButton {
                        implicitWidth: adaptiveRow.implicitWidth + Theme.space.md * 2
                        implicitHeight: 34
                        radius: Theme.radius.pill
                        shadowOffset: Theme.shadow.sm
                        baseColor: Settings.data.wallpaper.adaptive
                            ? Theme.color.pink : Theme.color.base
                        hoverColor: Theme.color.lavender
                        onClicked: {
                            Wallpaper.selectAdaptive();
                            ShellState.closeWallpaperPicker();
                        }

                        RowLayout {
                            id: adaptiveRow
                            anchors.centerIn: parent
                            spacing: Theme.space.xs

                            BrutalIcon {
                                text: Theme.dark ? Icons.moon : Icons.sun
                                font.pixelSize: Theme.font.size.sm
                            }

                            BrutalText {
                                text: Settings.data.wallpaper.adaptive ? "Auto: On" : "Auto"
                                font.pixelSize: Theme.font.size.xs
                                font.weight: Theme.font.weight.bold
                            }
                        }
                    }

                    BrutalPill {
                        text: `${win.results.length}`
                        color: Theme.color.lavender
                    }
                }

                // ── Lighthouse Spotlight Preview ───────────────────────────
                BrutalBox {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Theme.radius.lg
                    color: Theme.color.base
                    shadowOffset: Theme.shadow.md

                    ClippingRectangle {
                        anchors.fill: parent
                        anchors.margins: 3
                        radius: Theme.radius.md
                        color: Theme.color.crust

                        Image {
                            id: spotlight
                            anchors.fill: parent
                            visible: win.selectedFile !== ""
                            source: win.selectedFile === "" ? "" : `file://${win.selectedFile}`
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            sourceSize.width: 960
                            sourceSize.height: 540
                        }

                        // Empty state
                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: Theme.space.xs
                            visible: win.results.length === 0

                            BrutalText {
                                Layout.alignment: Qt.AlignHCenter
                                font.pixelSize: Theme.font.size.md
                                text: Wallpaper.scanning ? "Looking…"
                                    : Wallpaper.available.length === 0 ? "No wallpapers found"
                                    : "Nothing matches"
                            }
                        }

                        // Left / Right spotlight arrows
                        BrutalIconButton {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: Theme.space.md
                            visible: win.results.length > 1
                            icon: Icons.chevronLeft
                            size: 32
                            iconSize: Theme.font.icon.md
                            baseColor: Theme.color.base
                            hoverColor: Theme.color.pink
                            onClicked: win.move(-1)
                        }

                        BrutalIconButton {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.rightMargin: Theme.space.md
                            visible: win.results.length > 1
                            icon: Icons.chevronRight
                            size: 32
                            iconSize: Theme.font.icon.md
                            baseColor: Theme.color.base
                            hoverColor: Theme.color.pink
                            onClicked: win.move(1)
                        }

                        // Bottom info overlay bar
                        BrutalBox {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.margins: Theme.space.md
                            visible: win.selectedFile !== ""
                            implicitHeight: infoRow.implicitHeight + Theme.space.sm * 2
                            radius: Theme.radius.md
                            color: Theme.color.base
                            shadowOffset: Theme.shadow.sm

                            RowLayout {
                                id: infoRow
                                anchors.fill: parent
                                anchors.leftMargin: Theme.space.md
                                anchors.rightMargin: Theme.space.md
                                spacing: Theme.space.sm

                                BrutalText {
                                    Layout.fillWidth: true
                                    text: Wallpaper.title(win.selectedFile)
                                    font.pixelSize: Theme.font.size.md
                                    font.weight: Theme.font.weight.bold
                                    elide: Text.ElideMiddle
                                }

                                BrutalPill {
                                    visible: win.selectedFile === Wallpaper.path
                                    text: "ACTIVE"
                                    color: Theme.color.mint
                                }

                                BrutalButton {
                                    implicitWidth: applyText.implicitWidth + Theme.space.md * 2
                                    implicitHeight: 24
                                    radius: Theme.radius.pill
                                    shadowOffset: Theme.shadow.sm
                                    baseColor: Theme.color.pink
                                    hoverColor: Theme.color.lavender
                                    onClicked: win.activate()

                                    BrutalText {
                                        id: applyText
                                        anchors.centerIn: parent
                                        text: "Apply"
                                        font.pixelSize: Theme.font.size.xs
                                        font.weight: Theme.font.weight.bold
                                    }
                                }
                            }
                        }
                    }
                }

                // ── Horizontal Filmstrip Carousel ──────────────────────────
                ListView {
                    id: strip

                    Layout.fillWidth: true
                    implicitHeight: 96
                    orientation: ListView.Horizontal
                    spacing: Theme.space.sm
                    clip: true
                    model: win.results
                    currentIndex: win.selected
                    highlightMoveDuration: 180

                    delegate: Item {
                        id: tile

                        required property int index
                        required property string modelData

                        width: 148
                        height: strip.height - Theme.shadow.md

                        readonly property bool active: tile.index === win.selected
                        readonly property bool current: tile.modelData === Wallpaper.path

                        BrutalBox {
                            anchors.fill: parent
                            anchors.topMargin: tile.active ? 0 : 4
                            color: Theme.color.base
                            radius: Theme.radius.md
                            shadowOffset: tile.active ? Theme.shadow.md : Theme.shadow.sm
                            border.width: tile.active ? 3 : 2
                            border.color: tile.active ? Theme.color.pink : Theme.color.ink

                            ClippingRectangle {
                                anchors.fill: parent
                                anchors.margins: 2
                                radius: Theme.radius.sm
                                color: Theme.color.mantle

                                Image {
                                    anchors.fill: parent
                                    source: `file://${tile.modelData}`
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    sourceSize.width: 240
                                    sourceSize.height: 140
                                }

                                BrutalBox {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 4
                                    visible: tile.current
                                    implicitWidth: 20
                                    implicitHeight: 20
                                    radius: Theme.radius.xs
                                    color: Theme.color.mint
                                    shadowOffset: 0

                                    BrutalIcon {
                                        anchors.centerIn: parent
                                        text: Icons.check
                                        font.pixelSize: Theme.font.size.xs
                                    }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: win.selected = tile.index
                                onClicked: {
                                    win.selected = tile.index;
                                    strip.positionViewAtIndex(win.selected, ListView.Center);
                                }
                            }
                        }
                    }
                }

                // ── Footer ─────────────────────────────────────────────────
                BrutalText {
                    Layout.fillWidth: true
                    dim: true
                    font.pixelSize: Theme.font.size.xs
                    elide: Text.ElideRight
                    text: "←→ or click to preview · Return or Apply to set · Esc close"
                }
            }
        }
    }
}
