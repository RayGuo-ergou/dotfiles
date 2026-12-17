pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.config

// Workspace switcher for one monitor: the workspaces that exist on it, in order.
// The active one is highlighted (blue on the focused monitor, grey otherwise); dots
// under a number show how many windows it holds (max 3); urgent is a red number + dot.
Module {
    id: root

    required property HyprlandMonitor monitor

    readonly property bool monitorFocused: Hyprland.focusedMonitor === monitor

    horizontalPadding: 5
    spacing: 2
    interactive: false

    function cycle(direction) {
        Hyprland.dispatch(direction > 0 ? 'hl.dsp.focus({ workspace = "e-1" })' : 'hl.dsp.focus({ workspace = "e+1" })');
    }

    Repeater {
        model: ScriptModel {
            values: (Hyprland.workspaces?.values ?? []).filter(workspace => workspace.id > 0 && workspace.monitor === root.monitor)
        }

        delegate: Rectangle {
            id: slot

            required property HyprlandWorkspace modelData
            readonly property bool active: modelData.active
            readonly property bool urgent: modelData.urgent && !active
            readonly property int windowCount: modelData.toplevels?.values.length ?? 0

            implicitWidth: 28
            implicitHeight: Theme.controlSize
            radius: Theme.controlRadius
            color: {
                if (active)
                    return root.monitorFocused ? Theme.blue : Theme.surface2;
                return slotMouse.containsMouse ? Theme.surface0 : "transparent";
            }

            BarText {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: slot.windowCount > 0 || slot.urgent ? -2 : 0
                text: slot.modelData.name
                font.pixelSize: Theme.fontSizeSmall
                font.weight: slot.active ? Font.Bold : Font.DemiBold
                color: {
                    if (slot.active)
                        return root.monitorFocused ? Theme.crust : Theme.text;
                    return slot.urgent ? Theme.red : Theme.subtext1;
                }
            }

            // window-count dots (max 3), or a single red dot when urgent
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 4
                spacing: 2

                Repeater {
                    model: slot.urgent ? 1 : Math.min(3, slot.windowCount)

                    delegate: Rectangle {
                        width: 3
                        height: 3
                        radius: 1.5
                        color: {
                            if (slot.urgent)
                                return Theme.red;
                            if (slot.active)
                                return root.monitorFocused ? Theme.crust : Theme.text;
                            return Theme.overlay1;
                        }
                    }
                }
            }

            MouseArea {
                id: slotMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: slot.modelData.activate()
                onWheel: function (wheel) {
                    const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
                    if (delta !== 0)
                        root.cycle(delta > 0 ? 1 : -1);
                    wheel.accepted = true;
                }
            }
        }
    }
}
