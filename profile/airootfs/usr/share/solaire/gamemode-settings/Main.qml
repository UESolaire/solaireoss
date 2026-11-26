/* Game Mode Settings window (matches the "Settings → Gaming" mockup). */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: win
    width: 880; height: 680
    minimumWidth: 640; minimumHeight: 560
    visible: true
    title: "Game Mode Settings"

    SystemPalette { id: pal; colorGroup: SystemPalette.Active }
    color: pal.window
    readonly property color amber: "#FF8A4D"
    readonly property var outs: backend.outputs
    readonly property var conf: backend.conf

    // Scale the monitor boxes so the widest arrangement fits
    readonly property real totalW: {
        var w = 0;
        for (var i = 0; i < outs.length; i++) w += outs[i].width;
        return Math.max(w, 1);
    }

    ScrollView {
        anchors.fill: parent
        contentWidth: availableWidth

        ColumnLayout {
            width: parent.width
            spacing: 18

            Item { Layout.preferredHeight: 8 }

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 32; Layout.rightMargin: 32
                ColumnLayout {
                    Layout.fillWidth: true
                    Label { text: "Gaming"; font.pixelSize: 24; font.weight: Font.DemiBold }
                    Label {
                        text: "Game Mode is a separate, full-screen session running Steam Big Picture. Your desktop closes while you play."
                        wrapMode: Text.WordWrap; opacity: 0.75; Layout.fillWidth: true
                    }
                }
                Button {
                    text: "Switch to Game Mode"
                    highlighted: true
                    palette.button: win.amber
                    palette.buttonText: "#1A1028"
                    onClicked: backend.switchNow()
                }
            }

            // ---- screen picker ----
            Frame {
                Layout.fillWidth: true
                Layout.leftMargin: 32; Layout.rightMargin: 32
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 12
                    Label { text: "Open Game Mode on"; font.weight: Font.DemiBold }
                    Label {
                        visible: outs.length === 0
                        text: "Couldn't detect your screens. Game Mode will use your main screen."
                        opacity: 0.75
                    }
                    Row {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 24
                        Repeater {
                            model: outs
                            delegate: Column {
                                spacing: 8
                                readonly property bool chosen: conf.OUTPUT === modelData.name
                                readonly property real scale: Math.min(0.45, 560 / win.totalW)
                                Rectangle {
                                    width: modelData.width * parent.scale * 0.55
                                    height: modelData.height * parent.scale * 0.55
                                    radius: 10
                                    color: Qt.rgba(0.1, 0.12, 0.25, 1)
                                    border.width: parent.chosen ? 3 : 1
                                    border.color: parent.chosen ? win.amber : Qt.rgba(1, 1, 1, 0.4)
                                    gradient: Gradient {
                                        GradientStop { position: 0; color: "#0B1E44" }
                                        GradientStop { position: 0.55; color: "#1A55A8" }
                                        GradientStop { position: 0.56; color: "#E8762F" }
                                        GradientStop { position: 1; color: "#140C10" }
                                    }
                                    Rectangle {
                                        visible: parent.parent.chosen
                                        anchors { top: parent.top; right: parent.right; margins: 8 }
                                        radius: height / 2; color: win.amber
                                        width: tag.implicitWidth + 16; height: tag.implicitHeight + 6
                                        Label { id: tag; anchors.centerIn: parent; text: "Game Mode"; color: "#1A1028"; font.weight: Font.Bold; font.pixelSize: 11 }
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: backend.set("OUTPUT", modelData.name)
                                    }
                                    Accessible.role: Accessible.RadioButton
                                    Accessible.name: modelData.name
                                    Accessible.checked: parent.chosen
                                }
                                Label {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: "<b>" + modelData.name + "</b>" + (modelData.primary ? " (main)" : "")
                                          + " · " + modelData.width + " × " + modelData.height + " · " + modelData.refresh + " Hz"
                                    textFormat: Text.StyledText
                                }
                            }
                        }
                    }
                }
            }

            // ---- other screens ----
            Frame {
                Layout.fillWidth: true
                Layout.leftMargin: 32; Layout.rightMargin: 32
                visible: outs.length > 1
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 8
                    Label { text: "Other screens while in Game Mode"; font.weight: Font.DemiBold }
                    RadioButton {
                        text: "Off (black) — best performance, HDR available"
                        checked: conf.SECOND_SCREEN !== "apps"
                        onClicked: backend.set("SECOND_SCREEN", "off")
                    }
                    RadioButton {
                        text: "Use a screen for apps, like Discord or Chrome"
                        checked: conf.SECOND_SCREEN === "apps"
                        onClicked: backend.set("SECOND_SCREEN", "apps")
                    }
                    ColumnLayout {
                        visible: conf.SECOND_SCREEN === "apps"
                        Layout.leftMargin: 32
                        spacing: 6
                        RowLayout {
                            Label { text: "Screen for apps:" }
                            ComboBox {
                                id: secondBox
                                model: outs.filter(function(o) { return o.name !== conf.OUTPUT; }).map(function(o) { return o.name; })
                                currentIndex: Math.max(0, model.indexOf(conf.SECOND_OUTPUT))
                                onActivated: backend.set("SECOND_OUTPUT", currentText)
                                Accessible.name: "Screen for apps"
                            }
                        }
                        CheckBox {
                            text: "Open Discord automatically (your game shows in Discord while you play)"
                            checked: (" " + conf.SECOND_APPS + " ").indexOf(" discord ") >= 0
                            onToggled: backend.setApp("discord", checked)
                        }
                        CheckBox {
                            text: "Open Google Chrome automatically"
                            checked: (" " + conf.SECOND_APPS + " ").indexOf(" google-chrome ") >= 0
                            onToggled: backend.setApp("google-chrome", checked)
                        }
                        CheckBox {
                            text: "Show the app launcher on that screen"
                            checked: conf.SECOND_LAUNCHER !== "0"
                            onToggled: backend.set("SECOND_LAUNCHER", checked ? "1" : "0")
                        }
                        Label {
                            text: "Uses a little more graphics power, and HDR isn't available in this mode. Turn the screen off from its launcher; turn it back on by launching “Second Screen” from Steam (add it once via Steam → Add a Non-Steam Game)."
                            opacity: 0.7; wrapMode: Text.WordWrap; Layout.fillWidth: true; font.pixelSize: 12
                        }
                    }
                }
            }

            // ---- options ----
            Frame {
                Layout.fillWidth: true
                Layout.leftMargin: 32; Layout.rightMargin: 32
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 4
                    Repeater {
                        model: [
                            { key: "BOOT_TO_GAMEMODE", on: "1", off: "0", title: "Start in Game Mode when the PC turns on", sub: "Like a console. The desktop is one click away." },
                            { key: "OVERLAY", on: "1", off: "0", title: "Performance overlay", sub: "FPS, GPU and CPU stats in the corner" },
                            { key: "X3D", on: "cache", off: "leave", title: "Prefer V-Cache cores while gaming", sub: "Ryzen X3D CPUs. Best for most games." },
                            { key: "VRR", on: "1", off: "0", title: "Variable refresh rate", sub: "G-Sync compatible. Smoother, no tearing." },
                            { key: "HDR", on: "1", off: "0", title: "HDR", sub: "Only if your screen supports HDR" },
                            { key: "DISCORD_BRIDGE", on: "1", off: "0", title: "Show Windows games in Discord", sub: "Discord activity for games running through Proton (applies next time you enter Game Mode or sign in)" }
                        ]
                        delegate: RowLayout {
                            Layout.fillWidth: true
                            Layout.preferredWidth: parent ? parent.width : 0
                            Layout.topMargin: 4; Layout.bottomMargin: 4
                            ColumnLayout {
                                spacing: 0
                                Label { text: modelData.title }
                                Label { text: modelData.sub; opacity: 0.7; font.pixelSize: 12 }
                            }
                            Item { Layout.fillWidth: true }
                            Switch {
                                checked: conf[modelData.key] === modelData.on
                                onToggled: backend.set(modelData.key, checked ? modelData.on : modelData.off)
                                Accessible.name: modelData.title
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.leftMargin: 32; Layout.rightMargin: 32; Layout.fillWidth: true
                ColumnLayout {
                    Label { text: "Proton versions" }
                    Label { text: "Install GE-Proton and other versions with ProtonUp-Qt, then pick one per game in Steam."; opacity: 0.7; font.pixelSize: 12; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                    Layout.fillWidth: true
                }
                Button { text: "Open ProtonUp-Qt"; onClicked: backend.openProtonUp() }
            }

            Label {
                Layout.leftMargin: 32; Layout.rightMargin: 32; Layout.fillWidth: true
                text: "ProtonDB ratings appear on each game's page in Game Mode (ProtonDB Badges, via Decky Loader: press the … button → Decky to change its settings). Frame rate limits are in the Game Mode quick menu."
                opacity: 0.65; wrapMode: Text.WordWrap; font.pixelSize: 12
            }
            Item { Layout.preferredHeight: 16 }
        }
    }
}
