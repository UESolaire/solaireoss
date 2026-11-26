// One Control Centre button: a glass circle (or pill when `label` is set).
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami

Item {
    id: tile
    property string iconName
    property string label: ""
    property string sublabel: ""
    property bool active: false
    property bool amberWhenActive: false
    signal clicked()

    readonly property bool pill: label.length > 0
    readonly property real unit: Kirigami.Units.gridUnit * 4

    Layout.preferredHeight: unit
    Layout.preferredWidth: pill ? unit * 2 + Kirigami.Units.largeSpacing : unit
    Layout.columnSpan: pill ? 2 : 1

    Accessible.role: Accessible.Button
    Accessible.name: label.length ? label : iconName
    Accessible.checkable: true
    Accessible.checked: active

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: tile.pill ? Qt.rgba(1, 0.92, 0.86, 0.14)
             : tile.active ? (tile.amberWhenActive ? "#FF8A4D" : "#FFFFFF") : Qt.rgba(1, 0.92, 0.86, 0.14)
        border.width: 1
        border.color: Qt.rgba(1, 0.86, 0.7, mouse.containsMouse ? 0.55 : 0.3)
        Behavior on color { ColorAnimation { duration: 150 } }

        RowLayout {
            anchors.fill: parent
            anchors.margins: tile.pill ? Kirigami.Units.smallSpacing * 2 : 0
            spacing: Kirigami.Units.largeSpacing

            Rectangle {
                Layout.alignment: tile.pill ? Qt.AlignLeft | Qt.AlignVCenter : Qt.AlignCenter
                Layout.preferredWidth: tile.pill ? parent.height : Kirigami.Units.iconSizes.medium
                Layout.preferredHeight: Layout.preferredWidth
                Layout.fillWidth: !tile.pill
                radius: width / 2
                color: tile.pill ? (tile.active ? "#FFFFFF" : Qt.rgba(1, 1, 1, 0.2)) : "transparent"
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: Kirigami.Units.iconSizes.medium; height: width
                    source: tile.iconName
                    color: (tile.active && (tile.pill || !tile.amberWhenActive)) ? "#C2551C"
                         : (tile.active && tile.amberWhenActive) ? "#1A1028" : "#FFFFFF"
                    isMask: true
                }
            }
            ColumnLayout {
                visible: tile.pill
                Layout.fillWidth: true
                spacing: 0
                PC3.Label { text: tile.label; font.weight: Font.DemiBold; color: "white"; elide: Text.ElideRight; Layout.fillWidth: true }
                PC3.Label { text: tile.sublabel; opacity: 0.85; color: "white"; elide: Text.ElideRight; Layout.fillWidth: true; visible: text.length > 0 }
            }
        }
    }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tile.clicked() }
}
