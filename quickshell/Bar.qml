import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.components
import qs.config

PanelWindow {
    id: root

    required property ShellScreen targetScreen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(targetScreen)

    screen: targetScreen
    color: "transparent"
    implicitHeight: Theme.barHeight + Theme.barMargin
    exclusiveZone: Theme.barHeight + Theme.barMargin

    anchors {
        top: true
        left: true
        right: true
    }

    Item {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Theme.barMargin
        anchors.leftMargin: Theme.barMargin
        anchors.rightMargin: Theme.barMargin
        height: Theme.barHeight

        MouseArea {
            x: -Theme.barMargin
            y: -Theme.barMargin
            width: Math.max(220, workspaceSwitcher.width + Theme.barMargin * 2)
            height: parent.height + Theme.barMargin
            acceptedButtons: Qt.NoButton

            onWheel: function (wheel) {
                const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
                if (delta !== 0) {
                    workspaceSwitcher.cycle(delta > 0 ? 1 : -1);
                    wheel.accepted = true;
                }
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 6
            spacing: 8

            Workspaces {
                id: workspaceSwitcher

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

            ScreenShare {
                Layout.alignment: Qt.AlignVCenter
            }

            Volume {
                Layout.alignment: Qt.AlignVCenter
            }

            Battery {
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
