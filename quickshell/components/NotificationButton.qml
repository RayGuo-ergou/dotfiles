import QtQuick
import Quickshell
import qs.config
import qs.services

Module {
    id: root

    horizontalPadding: 10
    spacing: 5

    readonly property string screenName: QsWindow.window?.screen?.name ?? ""

    property NotificationCenter center: NotificationCenter {
        barWindow: QsWindow.window
        visible: root.screenName !== "" && NotificationState.openScreen === root.screenName
    }

    onClicked: function (mouse) {
        if (mouse.button === Qt.LeftButton)
            NotificationState.toggleCenter(root.screenName);
        else if (mouse.button === Qt.RightButton)
            NotificationState.toggleDnd();
    }

    BarText {
        text: NotificationState.dnd ? "󰪑" : NotificationState.count > 0 ? "󰂚" : "󰂜"
        color: NotificationState.dnd ? Theme.yellow : NotificationState.count > 0 ? Theme.lavender : Theme.overlay1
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
