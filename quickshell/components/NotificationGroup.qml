pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.config
import qs.services

// One app's notifications. Collapsed it shows the latest one; expanded shows all.
Column {
    id: root

    required property var group
    property bool expanded: false

    readonly property var latest: group.items[0]
    readonly property int hiddenCount: group.items.length - 1

    signal toggleExpanded

    spacing: 6

    // ---- header ----
    Item {
        width: parent.width
        height: 30

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 4
            spacing: 8

            IconImage {
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18
                source: root.latest?.appIcon ?? ""
                visible: source.toString().length > 0 && status !== Image.Error
                asynchronous: true
                mipmap: true
            }

            BarText {
                Layout.fillWidth: true
                text: root.group.appName
                color: Theme.subtext1
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            // expand / collapse
            Rectangle {
                visible: root.hiddenCount > 0
                implicitWidth: expandLabel.implicitWidth + 16
                implicitHeight: 24
                radius: 12
                color: expandMouse.containsMouse ? Theme.surface1 : Theme.surface0

                BarText {
                    id: expandLabel

                    anchors.centerIn: parent
                    text: root.expanded ? "Show less  ▴" : `+${root.hiddenCount} more  ▾`
                    color: Theme.text
                    font.pixelSize: 12
                }

                MouseArea {
                    id: expandMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.toggleExpanded()
                }
            }

            // dismiss whole group
            Rectangle {
                implicitWidth: 24
                implicitHeight: 24
                radius: 12
                color: clearMouse.containsMouse ? Theme.red : "transparent"

                BarText {
                    anchors.centerIn: parent
                    text: "×"
                    color: clearMouse.containsMouse ? Theme.crust : Theme.overlay1
                    font.pixelSize: 16
                }

                MouseArea {
                    id: clearMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: NotificationState.dismissGroup(root.group)
                }
            }
        }
    }

    // ---- notifications ----
    Repeater {
        model: ScriptModel {
            values: root.expanded ? root.group.items : root.group.items.slice(0, 1)
        }

        delegate: NotificationCard {
            required property NotificationItem modelData

            width: root.width
            item: modelData
        }
    }

    // Stacked-card hint when collapsed.
    Item {
        visible: !root.expanded && root.hiddenCount > 0
        width: parent.width
        height: 4
        z: -1

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: -12
            width: parent.width - 24
            height: 16
            radius: Theme.moduleRadius
            color: Theme.surface0
            border.width: 1
            border.color: Theme.moduleBorder
        }
    }
}
