import QtQuick
import Quickshell
import "../config"

Module {
    interactive: false
    spacing: 8

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    BarText {
        text: "󰃭"
        color: Theme.yellow
        font.pixelSize: Theme.fontSize
    }

    BarText {
        text: Qt.formatDateTime(clock.date, "ddd  MMM d")
        color: Theme.subtext1
        font.pixelSize: Theme.fontSizeSmall
    }

    Rectangle {
        implicitWidth: 4
        implicitHeight: 4
        radius: 2
        color: Theme.surface2
    }

    BarText {
        text: Qt.formatDateTime(clock.date, "HH:mm")
        color: Theme.blue
        font.weight: Font.Bold
    }
}
