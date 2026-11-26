/* "Let's connect you to a network" page for the SolaireOS installer.
 * Talks to solaire-installer-helper (iwd) on 127.0.0.1:7300. */
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.3

Item {
    id: page
    SystemPalette { id: pal; colorGroup: SystemPalette.Active }

    property var networks: []
    property string connected: ""
    property string device: ""
    property string selected: ""
    property string status: ""
    property bool busy: false

    function call(path, cb) {
        var x = new XMLHttpRequest();
        x.onreadystatechange = function() {
            if (x.readyState === XMLHttpRequest.DONE) {
                busy = false;
                if (x.status === 200) { try { cb(JSON.parse(x.responseText)); } catch (e) {} }
                else status = "Couldn't reach the network service.";
            }
        };
        busy = true;
        x.open("GET", "http://127.0.0.1:7300" + path);
        x.send();
    }
    function apply(r) {
        device = r.device || "";
        connected = r.connected || "";
        networks = r.networks || [];
    }
    function scan() { status = ""; call("/wifi/scan", apply); }

    Component.onCompleted: scan()
    Timer { interval: 5000; running: true; repeat: true; onTriggered: if (!busy && page.visible) call("/wifi", apply) }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 48
        spacing: 56

        Rectangle {
            Layout.preferredWidth: 300; Layout.preferredHeight: 300
            Layout.alignment: Qt.AlignVCenter
            radius: 150
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#6A3226" }
                GradientStop { position: 1.0; color: pal.window }
            }
            Canvas {
                anchors.centerIn: parent
                width: 140; height: 110
                onPaint: {
                    var c = getContext("2d");
                    c.reset();
                    c.strokeStyle = "#FF8A4D"; c.lineWidth = 12; c.lineCap = "round";
                    for (var i = 0; i < 3; i++) {
                        c.beginPath();
                        c.arc(70, 100, 30 + i * 30, Math.PI * 1.25, Math.PI * 1.75);
                        c.stroke();
                    }
                    c.fillStyle = "#FF8A4D"; c.beginPath(); c.arc(70, 100, 9, 0, Math.PI * 2); c.fill();
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.maximumWidth: 640
            Layout.alignment: Qt.AlignVCenter
            spacing: 14

            Label { text: "Let's connect you to a network"; font.pixelSize: 30; font.weight: Font.DemiBold; color: pal.windowText; wrapMode: Text.WordWrap; Layout.fillWidth: true }
            Label {
                text: device ? "You'll need the internet to get Google Chrome and updates. A network cable works too — if it's plugged in, just press Next."
                             : "No Wi-Fi adapter found. If your network cable is plugged in, press Next."
                color: pal.windowText; opacity: 0.75; wrapMode: Text.WordWrap; Layout.fillWidth: true
            }

            Frame {
                visible: device !== ""
                Layout.fillWidth: true
                Layout.preferredHeight: 280
                padding: 0
                ListView {
                    id: list
                    anchors.fill: parent
                    clip: true
                    model: networks
                    delegate: ItemDelegate {
                        width: list.width
                        highlighted: modelData.ssid === selected
                        onClicked: { selected = modelData.ssid; pass.text = ""; status = ""; }
                        contentItem: RowLayout {
                            Label { text: modelData.ssid; color: pal.windowText; Layout.fillWidth: true; elide: Text.ElideRight }
                            Label { text: modelData.ssid === connected ? "Connected" : (modelData.security === "open" ? "Open" : "Secured"); color: pal.windowText; opacity: 0.7 }
                            Label { text: "▂▄▆█".substring(0, Math.max(1, modelData.signal)); color: pal.windowText; opacity: 0.7 }
                        }
                    }
                }
            }

            RowLayout {
                visible: selected !== "" && selected !== connected
                Layout.fillWidth: true
                TextField { id: pass; Layout.fillWidth: true; placeholderText: "Password for " + selected; echoMode: TextInput.Password; onAccepted: join.clicked() }
                Button {
                    id: join
                    text: busy ? "Connecting…" : "Connect"
                    enabled: !busy
                    onClicked: {
                        status = "";
                        call("/wifi/connect?ssid=" + encodeURIComponent(selected) + "&pass=" + encodeURIComponent(pass.text), function(r) {
                            apply(r);
                            status = r.ok ? "Connected to " + selected : "Couldn't connect. Check the password and try again.";
                        });
                    }
                }
            }
            RowLayout {
                visible: device !== ""
                Button { text: "Refresh"; flat: true; enabled: !busy; onClicked: scan() }
                Label { text: status; color: pal.windowText; opacity: 0.8; Layout.fillWidth: true; wrapMode: Text.WordWrap }
            }
        }
    }
}
