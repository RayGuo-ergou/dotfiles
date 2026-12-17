import QtQuick
import Quickshell
import "../config"
import "../services"

Module {
    id: root

    horizontalPadding: 10
    spacing: 5

    property NotificationCenter center: NotificationCenter {
        targetScreen: QsWindow.window !== null ? QsWindow.window.screen : null
        visible: NotificationState.open && NotificationState.anchorItem === root
    }

    onClicked: function (mouse) {
        if (mouse.button === Qt.LeftButton)
            NotificationState.toggleCenter(root);
        else if (mouse.button === Qt.RightButton)
            NotificationState.toggleDnd();
    }

    BarText {
        text: NotificationState.dnd ? "󰪑" : NotificationState.count > 0 ? "󰂚" : "󰂜"
        color: NotificationState.dnd ? Theme.yellow : NotificationState.count > 0 ? Theme.red : Theme.blue
        font.pixelSize: Theme.fontSize + 1
    }

    BarText {
        visible: NotificationState.count > 0
        text: NotificationState.count > 99 ? "99+" : NotificationState.count
        color: Theme.text
        font.pixelSize: Theme.fontSizeSmall
        font.weight: Font.Bold
    }
}
