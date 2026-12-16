pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../config"
import "../services"

Column {
    id: root

    required property var groupData
    property bool collapsed: false

    signal toggleCollapse

    height: implicitHeight
    spacing: 6

    Rectangle {
        width: parent.width
        height: 46
        color: groupMouse.containsMouse ? Theme.surface0 : Theme.base
        radius: 10
        border.width: 1
        border.color: Theme.moduleBorder

        MouseArea {
            id: groupMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggleCollapse()
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 8

            BarText {
                text: root.collapsed ? "▸" : "▾"
                color: Theme.lavender
                font.pixelSize: 16
            }

            BarText {
                Layout.fillWidth: true
                text: root.groupData.appName + "  ·  " + root.groupData.notifications.length
                color: Theme.text
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Rectangle {
                implicitWidth: 26
                implicitHeight: 26
                color: dismissGroupMouse.containsMouse ? Theme.red : "transparent"
                radius: 7

                BarText {
                    anchors.centerIn: parent
                    text: "×"
                    color: dismissGroupMouse.containsMouse ? Theme.crust : Theme.overlay1
                    font.pixelSize: 18
                }

                MouseArea {
                    id: dismissGroupMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const notifications = [...root.groupData.notifications];
                        for (const notification of notifications)
                            NotificationState.dismiss(notification);
                    }
                }
            }
        }
    }

    Repeater {
        model: root.groupData.notifications

        delegate: NotificationCard {
            required property var modelData

            width: root.width
            visible: !root.collapsed
            notification: modelData
        }
    }
}
