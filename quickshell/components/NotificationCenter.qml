pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services

BarPopup {
    id: popup

    // App names whose groups are expanded; groups show only their latest notification otherwise.
    property var expandedApps: []

    title: "Notifications"
    implicitWidth: 440
    implicitHeight: Math.max(220, Math.min(720, (screen !== null ? screen.height : 800) - Theme.popupTop(screen) - Theme.popupEdgeMargin))
    anchors.right: true
    margins.right: Theme.popupEdgeMargin

    onCloseRequested: NotificationState.closeCenter()
    onVisibleChanged: {
        if (!visible)
            expandedApps = [];
    }

    function toggleGroup(appName) {
        expandedApps = expandedApps.includes(appName) ? expandedApps.filter(name => name !== appName) : expandedApps.concat([appName]);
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
            text: "Clear all"
            onClicked: NotificationState.clear()
        }
    ]

    // ---- do not disturb ----
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 58
        color: Theme.base
        radius: Theme.moduleRadius
        border.width: 1
        border.color: NotificationState.dnd ? Theme.yellow : Theme.moduleBorder

        Behavior on border.color {
            ColorAnimation {
                duration: Theme.animationDuration
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: NotificationState.toggleDnd()
        }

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
                    text: NotificationState.criticalBypassesDnd ? "Only critical notifications pop up" : "Silence notification popups"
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
                color: NotificationState.dnd ? Theme.yellow : Theme.surface2
                radius: 13

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.animationDuration
                    }
                }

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
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
        }
    }

    // ---- history ----
    ListView {
        id: list

        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: NotificationState.count > 0
        clip: true
        spacing: 10
        boundsBehavior: Flickable.StopAtBounds

        model: ScriptModel {
            values: popup.visible ? NotificationState.groups : []
            objectProp: "appName"
        }

        delegate: NotificationGroup {
            required property var modelData

            width: list.width
            group: modelData
            expanded: popup.expandedApps.includes(modelData.appName)
            onToggleExpanded: popup.toggleGroup(modelData.appName)
        }

        add: Transition {
            NumberAnimation {
                property: "opacity"
                from: 0
                to: 1
                duration: 180
            }
        }

        remove: Transition {
            ParallelAnimation {
                NumberAnimation {
                    property: "opacity"
                    to: 0
                    duration: 160
                }
                NumberAnimation {
                    property: "x"
                    to: 60
                    duration: 160
                    easing.type: Easing.InCubic
                }
            }
        }

        displaced: Transition {
            NumberAnimation {
                property: "y"
                duration: 180
                easing.type: Easing.OutCubic
            }
        }
    }

    // ---- empty state ----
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
