pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.config

// Screen-sharing indicator (was custom/screenshare in Waybar). Visible while
// xdg-desktop-portal-hyprland has a screencast node in PipeWire. Reacts to PipeWire
// directly, so there's no polling. The tooltip names the apps receiving the stream.
Module {
    id: root

    readonly property var portalNodes: (Pipewire.nodes?.values ?? []).filter(node => node.name === "xdg-desktop-portal-hyprland")
    readonly property bool sharing: portalNodes.length > 0

    // Nodes on the receiving end of the screencast (Discord, a browser, OBS...).
    readonly property var viewerNodes: {
        const nodes = [];
        for (const group of Pipewire.linkGroups?.values ?? []) {
            if (group.source !== null && group.target !== null && portalNodes.includes(group.source) && !nodes.includes(group.target))
                nodes.push(group.target);
        }
        return nodes;
    }
    readonly property var viewerNames: {
        const names = [];
        for (const node of viewerNodes) {
            const props = node.properties ?? {};
            const name = props["application.name"] || node.description || node.name;
            if (name && !names.includes(name))
                names.push(name);
        }
        return names;
    }

    visible: sharing
    interactive: false
    horizontalPadding: 10
    border.color: Theme.red

    // Bind viewer nodes so their application.name is available.
    PwObjectTracker {
        objects: root.viewerNodes
    }

    Item {
        id: content

        implicitWidth: row.implicitWidth
        implicitHeight: Theme.controlSize

        Row {
            id: row

            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 8
                height: 8
                radius: 4
                color: Theme.red
            }

            BarText {
                anchors.verticalCenter: parent.verticalCenter
                text: "󰍹"
                color: Theme.red
                font.pixelSize: Theme.fontSize + 1
            }
        }

        MouseArea {
            id: hoverArea

            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
        }

        BarTooltip {
            target: content
            shown: hoverArea.containsMouse
            text: root.viewerNames.length > 0 ? `Sharing your screen with ${root.viewerNames.join(", ")}` : "Sharing your screen"
        }
    }
}
