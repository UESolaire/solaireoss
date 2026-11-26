/* Slides shown while SolaireOS installs. */
import QtQuick 2.15
import calamares.slideshow 1.0

Presentation {
    id: presentation

    function nextSlide() { presentation.goToNextSlide(); }

    Timer {
        interval: 8000
        running: presentation.activatedInCalamares
        repeat: true
        onTriggered: nextSlide()
    }

    Rectangle { anchors.fill: parent; color: "#141019"; z: -1 }

    Slide {
        Column {
            anchors.centerIn: parent
            spacing: 14
            Image { source: "logo.png"; width: 120; height: 120; fillMode: Image.PreserveAspectFit; anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: "Installing SolaireOS"; color: "#F4EEF8"; font.pixelSize: 30; font.weight: Font.DemiBold; anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: "This might take a few minutes. Keep your PC on."; color: "#B9ADC6"; font.pixelSize: 16; anchors.horizontalCenter: parent.horizontalCenter }
        }
    }
    Slide {
        Column {
            anchors.centerIn: parent
            spacing: 12
            Text { text: "Tuned for your hardware"; color: "#F4EEF8"; font.pixelSize: 28; font.weight: Font.DemiBold; anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: "NVIDIA graphics driver, V-Cache core preference for games, Wi-Fi and RGB control."; color: "#B9ADC6"; font.pixelSize: 16; anchors.horizontalCenter: parent.horizontalCenter }
        }
    }
    Slide {
        Column {
            anchors.centerIn: parent
            spacing: 12
            Text { text: "Game Mode"; color: "#FF8A4D"; font.pixelSize: 28; font.weight: Font.DemiBold; anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: "A separate, console-style session with Steam and Proton. One click from the desktop."; color: "#B9ADC6"; font.pixelSize: 16; anchors.horizontalCenter: parent.horizontalCenter }
        }
    }
}
