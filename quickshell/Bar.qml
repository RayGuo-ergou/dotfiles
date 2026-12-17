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

    readonly property int topGap: Theme.barTopGap(targetScreen)
    readonly property int bottomGap: Theme.barBottomGap(targetScreen)

    screen: targetScreen
    color: "transparent"
    implicitHeight: topGap + Theme.barHeight
    // Also reserve the gap below the bar, so windows start bottomGap under it.
    exclusiveZone: topGap + Theme.barHeight + bottomGap

    anchors {
        top: true
        left: true
        right: true
    }

    Item {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: root.topGap
        anchors.leftMargin: Theme.barMargin
        anchors.rightMargin: Theme.barMargin
        height: Theme.barHeight

        MouseArea {
            x: -Theme.barMargin
            y: -root.topGap
            width: Math.max(220, workspaceSwitcher.width + Theme.barMargin * 2)
            height: parent.height + root.topGap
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
