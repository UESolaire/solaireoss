/* SolaireOS installer bottom bar: Music + Light/Dark on the left,
 * Back / Next on the right (like Windows setup). */
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.3
import io.calamares.ui 1.0
import io.calamares.core 1.0

Rectangle {
    id: nav
    color: pal.window
    height: 72

    SystemPalette { id: pal; colorGroup: SystemPalette.Active }

    property bool musicOn: true
    property bool dark: true

    function call(path, cb) {
        var x = new XMLHttpRequest();
        x.onreadystatechange = function() {
            if (x.readyState === XMLHttpRequest.DONE && x.status === 200 && cb) {
                try { cb(JSON.parse(x.responseText)); } catch (e) {}
            }
        };
        x.open("GET", "http://127.0.0.1:7300" + path);
        x.send();
    }

    Component.onCompleted: call("/music", function(r) { musicOn = r.playing; })

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 40
        anchors.rightMargin: 40
        spacing: 10

        Button {
            text: nav.musicOn ? "♪  Music on" : "♪  Music off"
            flat: true
            onClicked: nav.call("/music/toggle", function(r) { nav.musicOn = r.playing; })
            Accessible.name: nav.musicOn ? "Turn music off" : "Turn music on"
        }
        Button {
            text: nav.dark ? "Light mode" : "Dark mode"
            flat: true
            onClicked: {
                nav.dark = !nav.dark;
                nav.call(nav.dark ? "/theme/dark" : "/theme/light");
            }
        }

        Item { Layout.fillWidth: true }

        Button {
            text: ViewManager.backLabel
            visible: ViewManager.backAndNextVisible
            enabled: ViewManager.backEnabled
            onClicked: ViewManager.back()
        }
        Button {
            id: next
            text: ViewManager.nextLabel
            visible: ViewManager.backAndNextVisible
            enabled: ViewManager.nextEnabled
            highlighted: true
            onClicked: ViewManager.next()
            palette.button: "#FF8A4D"
            palette.buttonText: "#1A1028"
        }
        Button {
            text: ViewManager.quitLabel
            visible: ViewManager.quitVisible
            enabled: ViewManager.quitEnabled
            onClicked: ViewManager.quit()
        }
    }
}
