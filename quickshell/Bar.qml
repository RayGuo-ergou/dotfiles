import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import "components"
import "config"

PanelWindow {
    id: root

    required property ShellScreen targetScreen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(targetScreen)

    screen: targetScreen
    color: "transparent"
    implicitHeight: Theme.barHeight
    exclusiveZone: Theme.barHeight + Theme.barMargin

    anchors {
        top: true
        left: true
        right: true
    }

    margins {
        top: Theme.barMargin
        left: Theme.barMargin
        right: Theme.barMargin
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.bar
        radius: Theme.barRadius
        border.width: 1
        border.color: Theme.barBorder

        RowLayout {
            anchors.fill: parent
            anchors.margins: 6
            spacing: 8

            Workspaces {
                monitor: root.monitor
                Layout.alignment: Qt.AlignVCenter
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
            }

            Media {
                Layout.alignment: Qt.AlignVCenter
            }

            Tray {
                Layout.alignment: Qt.AlignVCenter
            }

            Volume {
                Layout.alignment: Qt.AlignVCenter
            }

            NotificationButton {
                Layout.alignment: Qt.AlignVCenter
            }
        }

        Clock {
            anchors.centerIn: parent
        }
    }

    NotificationToasts {
        targetScreen: root.targetScreen
        monitor: root.monitor
    }
}
