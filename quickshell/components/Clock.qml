import QtQuick
import Quickshell
import "../config"

Module {
    id: root

    property bool detailed: false
    property bool calendarOpen: false

    spacing: 8

    property CalendarPopup calendar: CalendarPopup {
        targetScreen: QsWindow.window !== null ? QsWindow.window.screen : null
        currentTime: clock.date
        visible: root.calendarOpen
        onCloseRequested: root.calendarOpen = false
    }

    onClicked: function (mouse) {
        if (mouse.button === Qt.LeftButton)
            root.detailed = !root.detailed;
        else if (mouse.button === Qt.RightButton)
            root.calendarOpen = !root.calendarOpen;
    }

    SystemClock {
        id: clock

        precision: root.detailed ? SystemClock.Seconds : SystemClock.Minutes
    }

    BarText {
        text: Qt.formatDateTime(clock.date, root.detailed ? "dddd, MMMM d, yyyy" : "ddd  MMM d")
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
        text: Qt.formatDateTime(clock.date, root.detailed ? "HH:mm:ss" : "HH:mm")
        color: Theme.blue
        font.weight: Font.Bold
    }
}
