import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../config"

Module {
    id: root

    required property HyprlandMonitor monitor

    horizontalPadding: 6
    spacing: 4

    function cycle(direction) {
        Hyprland.dispatch(direction > 0 ? 'hl.dsp.focus({ workspace = "e-1" })' : 'hl.dsp.focus({ workspace = "e+1" })');
    }

    onWheeled: function (direction) {
        root.cycle(direction);
    }

    Repeater {
        model: ScriptModel {
            values: Hyprland.workspaces.values.filter(workspace => workspace.id > 0 && workspace.monitor === root.monitor)
        }

        delegate: Rectangle {
            id: workspace

            required property var modelData
            readonly property bool active: modelData.active

            implicitWidth: active ? 40 : 28
            implicitHeight: Theme.controlSize
            radius: Theme.controlRadius
            color: active ? Theme.blue : modelData.urgent ? Theme.red : workspaceMouse.containsMouse ? Theme.surface1 : "transparent"
            border.width: active || modelData.urgent ? 0 : 1
            border.color: workspaceMouse.containsMouse ? Theme.surface2 : Theme.surface1

            Behavior on implicitWidth {
                NumberAnimation {
                    duration: Theme.animationDuration
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: Theme.animationDuration
                }
            }

            BarText {
                anchors.centerIn: parent
                text: workspace.modelData.name
                color: workspace.active || workspace.modelData.urgent ? Theme.crust : Theme.subtext1
                font.pixelSize: Theme.fontSizeSmall
                font.weight: workspace.active ? Font.Bold : Font.Medium
            }

            MouseArea {
                id: workspaceMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: workspace.modelData.activate()
            }
        }
    }
}
