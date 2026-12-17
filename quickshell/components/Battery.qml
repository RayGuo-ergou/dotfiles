import QtQuick
import qs.config
import qs.services

// Battery level in the bar. Hidden when there is no laptop battery (desktops).
// Left-click toggles the time remaining / to full.
Module {
    id: root

    property bool detailed: false

    readonly property color levelColor: {
        if (BatteryState.charging || BatteryState.full)
            return Theme.green;
        if (BatteryState.critical)
            return Theme.red;
        if (BatteryState.low)
            return Theme.peach;
        return Theme.text;
    }

    visible: BatteryState.available
    horizontalPadding: 10
    spacing: 6

    onClicked: function (mouse) {
        if (mouse.button === Qt.LeftButton)
            root.detailed = !root.detailed;
    }

    BarText {
        text: BatteryState.icon
        color: root.levelColor
        font.pixelSize: Theme.fontSize + 2
    }

    BarText {
        text: `${BatteryState.percent}%`
        color: BatteryState.low ? root.levelColor : Theme.text
        font.pixelSize: Theme.fontSizeSmall
        font.weight: BatteryState.low ? Font.Bold : Font.Medium
    }

    BarText {
        visible: root.detailed && BatteryState.timeLabel.length > 0
        text: BatteryState.timeLabel
        color: Theme.subtext1
        font.pixelSize: Theme.fontSizeSmall
    }
}
