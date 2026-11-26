/*
 * Solaire Island (v0.1): black pill in the top bar.
 *  - Compact: album art + animated bars while music plays, otherwise a small dot.
 *  - Click: expands to a now-playing card with previous / play-pause / next.
 * Uses Plasma 6's MPRIS model (the same one as the built-in Media Player widget).
 * Planned: timers, notifications, volume and Game Mode states (see mockups).
 */
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.plasma.private.mpris as Mpris
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property var player: mpris.currentPlayer
    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property bool playing: hasPlayer && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property color amber: "#FFB067"

    Mpris.Mpris2Model { id: mpris }

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    toolTipMainText: hasPlayer ? (player.track || "") : "Solaire Island"
    toolTipSubText: hasPlayer ? (player.artist || "") : "Nothing playing"

    compactRepresentation: MouseArea {
        id: compact
        Layout.minimumWidth: pill.width
        Layout.preferredWidth: pill.width
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        Rectangle {
            id: pill
            anchors.centerIn: parent
            height: Math.min(parent.height - 4, Kirigami.Units.gridUnit * 1.4)
            width: root.playing ? Kirigami.Units.gridUnit * 11 : Kirigami.Units.gridUnit * 6
            radius: height / 2
            color: "#08060C"
            border.color: Qt.rgba(1, 0.75, 0.47, compact.containsMouse ? 0.45 : 0.18)
            border.width: 1
            Behavior on width { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }

            Rectangle {
                id: art
                visible: root.hasPlayer
                anchors.left: parent.left
                anchors.leftMargin: 3
                anchors.verticalCenter: parent.verticalCenter
                width: pill.height - 6; height: width; radius: 6
                color: "#3A2F48"
                clip: true
                Image {
                    anchors.fill: parent
                    source: root.hasPlayer ? (root.player.artUrl || "") : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            Row {
                visible: root.playing
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Repeater {
                    model: 5
                    Rectangle {
                        width: 3; radius: 1.5; color: root.amber
                        anchors.verticalCenter: parent.verticalCenter
                        height: 4
                        SequentialAnimation on height {
                            running: root.playing
                            loops: Animation.Infinite
                            NumberAnimation { to: 6 + (index * 7 % 9); duration: 220 + index * 60 }
                            NumberAnimation { to: 4; duration: 260 + index * 40 }
                        }
                    }
                }
            }
        }
    }

    fullRepresentation: Item {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 22
        Layout.preferredHeight: Kirigami.Units.gridUnit * 9

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.largeSpacing

            RowLayout {
                spacing: Kirigami.Units.largeSpacing
                Rectangle {
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 3.4
                    Layout.preferredHeight: Layout.preferredWidth
                    radius: 10; color: "#3A2F48"; clip: true
                    Image {
                        anchors.fill: parent
                        source: root.hasPlayer ? (root.player.artUrl || "") : ""
                        fillMode: Image.PreserveAspectCrop
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    PC3.Label {
                        Layout.fillWidth: true
                        text: root.hasPlayer ? (root.player.track || "Unknown track") : "Nothing playing"
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    PC3.Label {
                        Layout.fillWidth: true
                        text: root.hasPlayer ? (root.player.artist || "") : "Play something in any app"
                        opacity: 0.75
                        elide: Text.ElideRight
                    }
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: Kirigami.Units.gridUnit * 2
                enabled: root.hasPlayer
                PC3.ToolButton { icon.name: "media-skip-backward"; onClicked: root.player.Previous(); Accessible.name: "Previous" }
                PC3.ToolButton {
                    icon.name: root.playing ? "media-playback-pause" : "media-playback-start"
                    onClicked: root.player.PlayPause()
                    Accessible.name: root.playing ? "Pause" : "Play"
                }
                PC3.ToolButton { icon.name: "media-skip-forward"; onClicked: root.player.Next(); Accessible.name: "Next" }
            }
        }
    }
}
