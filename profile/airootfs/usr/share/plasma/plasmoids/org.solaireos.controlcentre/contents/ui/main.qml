/*
 * SolaireOS Control Centre.
 * Toggle icon in the top bar; click to drop down the panel.
 * Controls use standard tools: nmcli (Wi-Fi), bluetoothctl, Plasma's
 * notification settings (Do Not Disturb), solaire-x3d (Gaming mode),
 * plasma-apply-colorscheme (dark/light), ddcutil (monitor brightness),
 * wpctl (volume) and MPRIS (now playing).
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.mpris as Mpris
import org.kde.notificationmanager as NotificationManager
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // ---------- state ----------
    property bool wifiOn: true
    property string wifiName: ""
    property bool btOn: false
    property bool gaming: false
    property bool dark: true
    property int volume: 50
    property int brightness: 70
    property bool brightnessAvailable: false

    readonly property bool dnd: notif.notificationsInhibitedUntil !== undefined
                                && notif.notificationsInhibitedUntil > new Date()
    readonly property var player: mpris.currentPlayer
    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property bool playing: hasPlayer && player.playbackStatus === Mpris.PlaybackStatus.Playing

    Mpris.Mpris2Model { id: mpris }
    NotificationManager.Settings { id: notif }

    // ---------- run shell commands ----------
    P5Support.DataSource {
        id: sh
        engine: "executable"
        connectedSources: []
        property var callbacks: ({})
        onNewData: (source, data) => {
            const cb = callbacks[source];
            delete callbacks[source];
            disconnectSource(source);
            if (cb) cb((data["stdout"] || "").trim(), data["exit code"]);
        }
        function run(cmd, cb) {
            // a unique suffix lets the same command run again while a previous one is pending
            const key = cmd + " #" + Date.now() + Math.random();
            if (cb) callbacks[key] = cb;
            connectSource(key);
        }
    }

    function refresh() {
        sh.run("nmcli radio wifi", out => wifiOn = out === "enabled");
        sh.run("nmcli -t -f active,ssid dev wifi | grep '^yes' | cut -d: -f2", out => wifiName = out);
        sh.run("bluetoothctl show | grep -q 'Powered: yes' && echo on || echo off", out => btOn = out === "on");
        sh.run("solaire-x3d status 2>/dev/null", out => gaming = out === "cache");
        sh.run("kreadconfig6 --group General --key ColorScheme", out => dark = out !== "SolaireLight");
        sh.run("wpctl get-volume @DEFAULT_AUDIO_SINK@", out => {
            const m = out.match(/Volume:\s*([0-9.]+)/);
            if (m) volume = Math.round(parseFloat(m[1]) * 100);
        });
        sh.run("ddcutil getvcp 10 --brief 2>/dev/null", out => {
            const p = out.split(/\s+/);
            brightnessAvailable = p.length >= 5 && p[0] === "VCP";
            if (brightnessAvailable) brightness = parseInt(p[3]);
        });
    }

    onExpandedChanged: if (expanded) refresh()
    Component.onCompleted: refresh()

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    toolTipMainText: "Control Centre"

    // ---------- top-bar icon ----------
    compactRepresentation: MouseArea {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 2.2
        Layout.preferredWidth: Layout.minimumWidth
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded
        Accessible.name: "Control Centre"
        Accessible.role: Accessible.Button

        Rectangle {
            anchors.centerIn: parent
            width: parent.width - 4; height: Math.min(parent.height - 6, Kirigami.Units.gridUnit * 1.3)
            radius: height / 2
            color: root.expanded ? Qt.rgba(1, 0.67, 0.35, 0.45) : (parent.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent")
            Column {
                anchors.centerIn: parent
                spacing: 2
                Repeater {
                    model: 2
                    Rectangle {
                        width: Kirigami.Units.gridUnit * 1.1; height: Kirigami.Units.gridUnit * 0.42
                        radius: height / 2; color: "transparent"; border.color: "white"; border.width: 1.5
                        Rectangle {
                            width: parent.height - 4; height: width; radius: width / 2; color: "white"
                            anchors.verticalCenter: parent.verticalCenter
                            x: index === 0 ? parent.width - width - 2 : 2
                        }
                    }
                }
            }
        }
    }

    // ---------- the panel ----------
    fullRepresentation: Item {
        Layout.preferredWidth: grid.implicitWidth + Kirigami.Units.largeSpacing * 4
        Layout.preferredHeight: grid.implicitHeight + Kirigami.Units.largeSpacing * 4

        GridLayout {
            id: grid
            anchors.centerIn: parent
            columns: 4
            rowSpacing: Kirigami.Units.largeSpacing
            columnSpacing: Kirigami.Units.largeSpacing
            readonly property real unit: Kirigami.Units.gridUnit * 4

            // Row 1-2: Wi-Fi pill + media card (2x2)
            Tile {
                iconName: root.wifiOn ? "network-wireless" : "network-wireless-disconnected"
                label: "Wi-Fi"
                sublabel: root.wifiOn ? (root.wifiName || "On") : "Off"
                active: root.wifiOn
                onClicked: sh.run("nmcli radio wifi " + (root.wifiOn ? "off" : "on"), () => root.refresh())
            }

            Rectangle {
                Layout.columnSpan: 2; Layout.rowSpan: 2
                Layout.preferredWidth: grid.unit * 2 + grid.columnSpacing
                Layout.preferredHeight: grid.unit * 2 + grid.rowSpacing
                radius: Kirigami.Units.gridUnit * 1.6
                color: Qt.rgba(1, 0.92, 0.86, 0.14)
                border.width: 1; border.color: Qt.rgba(1, 0.86, 0.7, 0.3)

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing * 1.5
                    Rectangle {
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 3; Layout.preferredHeight: Layout.preferredWidth
                        radius: 10; clip: true
                        gradient: Gradient { GradientStop { position: 0; color: "#FF8A5B" } GradientStop { position: 1; color: "#9B4DFF" } }
                        Image { anchors.fill: parent; source: root.hasPlayer ? (root.player.artUrl || "") : ""; fillMode: Image.PreserveAspectCrop }
                    }
                    Item { Layout.fillHeight: true }
                    PC3.Label { Layout.fillWidth: true; color: "white"; font.weight: Font.DemiBold; elide: Text.ElideRight
                                text: root.hasPlayer ? (root.player.track || "Unknown track") : "Not playing" }
                    PC3.Label { Layout.fillWidth: true; color: "white"; opacity: 0.85; elide: Text.ElideRight
                                text: root.hasPlayer ? (root.player.artist || "") : " " }
                    RowLayout {
                        Layout.fillWidth: true
                        enabled: root.hasPlayer
                        PC3.ToolButton { icon.name: "media-skip-backward"; onClicked: root.player.Previous(); Accessible.name: "Previous" }
                        Item { Layout.fillWidth: true }
                        PC3.ToolButton { icon.name: root.playing ? "media-playback-pause" : "media-playback-start"; onClicked: root.player.PlayPause(); Accessible.name: root.playing ? "Pause" : "Play" }
                        Item { Layout.fillWidth: true }
                        PC3.ToolButton { icon.name: "media-skip-forward"; onClicked: root.player.Next(); Accessible.name: "Next" }
                    }
                }
            }

            Tile {
                iconName: "preferences-system-bluetooth"
                active: root.btOn
                onClicked: sh.run("bluetoothctl power " + (root.btOn ? "off" : "on"), () => root.refresh())
            }
            Tile {
                iconName: "preferences-desktop-display"
                onClicked: { root.expanded = false; sh.run("kcmshell6 kcm_kscreen") }
            }

            // Row 3: Do Not Disturb pill, Gaming mode, Game Mode settings
            Tile {
                iconName: "notifications-disabled"
                label: "Do Not Disturb"
                sublabel: root.dnd ? "On" : "Off"
                active: root.dnd
                onClicked: {
                    if (root.dnd) {
                        notif.notificationsInhibitedUntil = undefined;
                        notif.revokeApplicationInhibitions();
                    } else {
                        const d = new Date(); d.setFullYear(d.getFullYear() + 1);
                        notif.notificationsInhibitedUntil = d;
                    }
                    notif.save();
                }
            }
            Tile {
                iconName: "input-gaming"
                active: root.gaming
                amberWhenActive: true
                onClicked: sh.run("solaire-x3d " + (root.gaming ? "frequency" : "cache"), () => root.refresh())
            }
            Tile {
                iconName: "applications-games"
                onClicked: { root.expanded = false; sh.run("steamos-session-select gamescope") }
            }

            // Row 4: Display brightness (external monitors via DDC/CI)
            Rectangle {
                Layout.columnSpan: 4; Layout.fillWidth: true
                Layout.preferredHeight: Kirigami.Units.gridUnit * 3.6
                radius: Kirigami.Units.gridUnit * 1.4
                color: Qt.rgba(1, 0.92, 0.86, 0.14); border.width: 1; border.color: Qt.rgba(1, 0.86, 0.7, 0.3)
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: Kirigami.Units.largeSpacing * 1.5
                    PC3.Label { text: root.brightnessAvailable ? "Display" : "Display (brightness not supported by this monitor)"; color: "white"; font.weight: Font.DemiBold }
                    RowLayout {
                        Kirigami.Icon { source: "brightness-low"; isMask: true; color: "white"; implicitWidth: Kirigami.Units.iconSizes.small; implicitHeight: implicitWidth }
                        PC3.Slider {
                            Layout.fillWidth: true; from: 0; to: 100; stepSize: 5
                            enabled: root.brightnessAvailable
                            value: root.brightness
                            onPressedChanged: if (!pressed) sh.run("ddcutil setvcp 10 " + Math.round(value))
                            Accessible.name: "Display brightness"
                        }
                        Kirigami.Icon { source: "brightness-high"; isMask: true; color: "white"; implicitWidth: Kirigami.Units.iconSizes.small; implicitHeight: implicitWidth }
                    }
                }
            }

            // Row 5: Sound
            Rectangle {
                Layout.columnSpan: 4; Layout.fillWidth: true
                Layout.preferredHeight: Kirigami.Units.gridUnit * 3.6
                radius: Kirigami.Units.gridUnit * 1.4
                color: Qt.rgba(1, 0.92, 0.86, 0.14); border.width: 1; border.color: Qt.rgba(1, 0.86, 0.7, 0.3)
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: Kirigami.Units.largeSpacing * 1.5
                    PC3.Label { text: "Sound"; color: "white"; font.weight: Font.DemiBold }
                    RowLayout {
                        Kirigami.Icon { source: "audio-volume-low"; isMask: true; color: "white"; implicitWidth: Kirigami.Units.iconSizes.small; implicitHeight: implicitWidth }
                        PC3.Slider {
                            Layout.fillWidth: true; from: 0; to: 100; stepSize: 1
                            value: root.volume
                            onMoved: sh.run("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ " + (value / 100).toFixed(2))
                            Accessible.name: "Volume"
                        }
                        PC3.ToolButton { icon.name: "audio-headphones"; Accessible.name: "Choose audio output"
                                         onClicked: { root.expanded = false; sh.run("kcmshell6 kcm_pulseaudio") } }
                    }
                }
            }

            // Row 6: Dark mode, Calculator, Game Mode settings, Screenshot
            Tile {
                iconName: "contrast"
                active: root.dark
                onClicked: sh.run("plasma-apply-colorscheme " + (root.dark ? "SolaireLight" : "SolaireDark"), () => root.refresh())
            }
            Tile { iconName: "accessories-calculator"; onClicked: { root.expanded = false; sh.run("kcalc") } }
            Tile { iconName: "preferences-desktop-gaming"; onClicked: { root.expanded = false; sh.run("solaire-gamemode-settings") } }
            Tile { iconName: "camera-photo"; onClicked: { root.expanded = false; sh.run("spectacle -r") } }
        }
    }
}
