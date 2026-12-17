pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services

BarPopup {
    id: popup

    property var collapsedApps: []

    title: "Notifications"
    implicitWidth: 420
    implicitHeight: Math.max(200, Math.min(640, (screen !== null ? screen.height : 800) - Theme.popupTop - Theme.popupEdgeMargin))
    anchors.right: true
    margins.right: Theme.popupEdgeMargin

    onCloseRequested: NotificationState.closeCenter()

    function toggleGroup(appName) {
        collapsedApps = collapsedApps.includes(appName) ? collapsedApps.filter(item => item !== appName) : collapsedApps.concat([appName]);
    }

    function reconcileCollapsed() {
        const appNames = NotificationState.groups.map(group => group.appName);
        collapsedApps = collapsedApps.filter(appName => appNames.includes(appName));
    }

    headerActions: [
        Rectangle {
            visible: NotificationState.count > 0
            implicitWidth: countText.implicitWidth + 16
            implicitHeight: 26
            color: Theme.blue
            radius: 13

            BarText {
                id: countText

                anchors.centerIn: parent
                text: NotificationState.count
                color: Theme.crust
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Font.Bold
            }
        },
        TextButton {
            visible: NotificationState.count > 0
            text: "Clear history"
            onClicked: NotificationState.clear()
        }
    ]

    Connections {
        target: NotificationState

        function onGroupsChanged() {
            popup.reconcileCollapsed();
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 58
        color: Theme.base
        radius: Theme.moduleRadius
        border.width: 1
        border.color: Theme.moduleBorder

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            BarText {
                text: NotificationState.dnd ? "󰪑" : "󰂜"
                color: NotificationState.dnd ? Theme.yellow : Theme.blue
                font.pixelSize: 20
            }

            ColumnLayout {
                spacing: 0

                BarText {
                    text: "Do not disturb"
                    color: Theme.text
                    font.weight: Font.DemiBold
                }

                BarText {
                    text: "Silence notification popups"
                    color: Theme.overlay1
                    font.pixelSize: Theme.fontSizeSmall
                }
            }

            Item {
                Layout.fillWidth: true
            }

            Rectangle {
                implicitWidth: 46
                implicitHeight: 26
                color: NotificationState.dnd ? Theme.blue : Theme.surface2
                radius: 13

                Rectangle {
                    x: NotificationState.dnd ? 23 : 3
                    width: 20
                    height: 20
                    anchors.verticalCenter: parent.verticalCenter
                    color: NotificationState.dnd ? Theme.crust : Theme.text
                    radius: 10

                    Behavior on x {
                        NumberAnimation {
                            duration: Theme.animationDuration
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: NotificationState.toggleDnd()
                }
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.moduleBorder
    }

    Flickable {
        id: list

        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: NotificationState.count > 0
        clip: true
        contentWidth: width
        contentHeight: groupColumn.implicitHeight

        WheelHandler {
            onWheel: function (wheel) {
                const maximum = Math.max(0, list.contentHeight - list.height);
                list.contentY = Math.max(0, Math.min(maximum, list.contentY - wheel.angleDelta.y));
                wheel.accepted = true;
            }
        }

        Column {
            id: groupColumn

            width: list.width
            spacing: 10

            BarText {
                visible: NotificationState.groups.length > 0
                text: "History"
                color: Theme.blue
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Font.Bold
            }

            Repeater {
                model: popup.visible ? NotificationState.groups : []

                delegate: NotificationGroup {
                    required property var modelData

                    width: groupColumn.width
                    groupData: modelData
                    collapsed: popup.collapsedApps.includes(modelData.appName)
                    onToggleCollapse: popup.toggleGroup(modelData.appName)
                }
            }
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: NotificationState.count === 0

        Column {
            anchors.centerIn: parent
            spacing: 8

            BarText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "󰂜"
                color: Theme.overlay1
                font.pixelSize: 38
            }

            BarText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "All caught up"
                color: Theme.text
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }

            BarText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "New notifications will appear here"
                color: Theme.overlay1
                font.pixelSize: Theme.fontSizeSmall
            }
        }
    }
}
