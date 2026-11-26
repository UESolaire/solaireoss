/* Second-screen launcher: dark and quiet, big tiles, mouse-friendly. */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: win
    visible: true
    visibility: Window.FullScreen
    color: "#07060A"
    title: "Second Screen"

    readonly property color amber: "#FF8A4D"

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 36

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "Second screen"
            color: "#F4EEF8"; font.pixelSize: 30; font.weight: Font.DemiBold
        }
        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "Open an app here while you play. Your game stays on the main screen."
            color: "#B9ADC6"; font.pixelSize: 16
        }

        GridLayout {
            Layout.alignment: Qt.AlignHCenter
            columns: Math.max(1, Math.min(apps.length, Math.floor((win.width - 80) / 190)))
            columnSpacing: 22; rowSpacing: 22
            Repeater {
                model: apps
                delegate: Button {
                    Layout.preferredWidth: 168; Layout.preferredHeight: 168
                    onClicked: backend.launch(modelData.id)
                    Accessible.name: "Open " + modelData.name
                    background: Rectangle {
                        radius: 28
                        color: parent.hovered ? "#2A2136" : "#17121F"
                        border.color: parent.activeFocus ? win.amber : "#3A2F48"
                        border.width: parent.activeFocus ? 2 : 1
                    }
                    contentItem: ColumnLayout {
                        spacing: 12
                        Image {
                            Layout.alignment: Qt.AlignHCenter
                            source: "image://icon/" + modelData.icon
                            sourceSize.width: 64; sourceSize.height: 64
                            Layout.preferredWidth: 64; Layout.preferredHeight: 64
                        }
                        Label {
                            Layout.alignment: Qt.AlignHCenter
                            text: modelData.name; color: "#F4EEF8"; font.pixelSize: 15
                        }
                    }
                }
            }
        }

        Button {
            Layout.alignment: Qt.AlignHCenter
            text: "Turn this screen off"
            onClicked: backend.screenOff()
            background: Rectangle { radius: 14; color: parent.hovered ? "#2A2136" : "transparent"; border.color: "#3A2F48" }
            contentItem: Label { text: parent.text; color: "#B9ADC6"; font.pixelSize: 15; horizontalAlignment: Text.AlignHCenter; leftPadding: 14; rightPadding: 14; topPadding: 8; bottomPadding: 8 }
        }
        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "To turn it back on: launch “Second Screen” from your Steam library."
            color: "#7A6E88"; font.pixelSize: 13
        }
    }
}
