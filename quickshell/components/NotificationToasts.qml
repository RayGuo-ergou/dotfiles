pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../config"
import "../services"

PanelWindow {
    id: popup

    required property ShellScreen targetScreen
    required property HyprlandMonitor monitor

    screen: targetScreen
    visible: NotificationState.toasts.length > 0 && !NotificationState.dnd && !NotificationState.open && monitor === Hyprland.focusedMonitor
    exclusionMode: ExclusionMode.Ignore
    aboveWindows: true
    focusable: false
    color: "transparent"
    mask: Region {
        item: toastStack
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    Item {
        id: toastStack

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: Theme.barHeight + Theme.barMargin + 10
        anchors.rightMargin: 12
        width: 390
        height: Math.min(600, toastColumn.implicitHeight)

        Flickable {
            id: list

            anchors.fill: parent
            clip: true
            contentWidth: width
            contentHeight: toastColumn.implicitHeight

            WheelHandler {
                onWheel: function (wheel) {
                    const maximum = Math.max(0, list.contentHeight - list.height);
                    list.contentY = Math.max(0, Math.min(maximum, list.contentY - wheel.angleDelta.y));
                    wheel.accepted = true;
                }
            }

            Column {
                id: toastColumn

                width: list.width
                spacing: 10

                Repeater {
                    model: ScriptModel {
                        values: popup.visible ? NotificationState.toasts : []
                        objectProp: "id"
                    }

                    delegate: NotificationCard {
                        required property var modelData

                        width: toastColumn.width
                        notification: modelData
                        toast: true
                    }
                }
            }
        }
    }
}
