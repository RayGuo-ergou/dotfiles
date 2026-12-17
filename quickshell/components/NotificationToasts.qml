pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.config
import qs.services

// Popup stack in the top-right corner of the focused monitor.
PanelWindow {
    id: popup

    required property ShellScreen targetScreen
    required property HyprlandMonitor monitor

    readonly property bool hasPopups: NotificationState.popups.length > 0

    screen: targetScreen
    // Stay mapped briefly after the last toast so its exit animation can play.
    visible: monitor === Hyprland.focusedMonitor && (hasPopups || linger.running)
    exclusionMode: ExclusionMode.Ignore
    aboveWindows: true
    focusable: false
    color: "transparent"
    mask: Region {
        item: toastList
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    onHasPopupsChanged: {
        if (!hasPopups)
            linger.restart();
    }

    Timer {
        id: linger

        interval: 300
    }

    ListView {
        id: toastList

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: Theme.popupTop(popup.screen)
        anchors.rightMargin: Theme.popupEdgeMargin
        width: 400
        height: Math.min(contentHeight, parent.height - Theme.popupTop(popup.screen) - Theme.popupEdgeMargin)
        spacing: 10
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds

        model: ScriptModel {
            values: NotificationState.popups
        }

        delegate: NotificationCard {
            required property NotificationItem modelData

            width: toastList.width
            item: modelData
            toast: true
        }

        add: Transition {
            ParallelAnimation {
                NumberAnimation {
                    property: "x"
                    from: 80
                    to: 0
                    duration: 220
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: 180
                }
            }
        }

        remove: Transition {
            ParallelAnimation {
                NumberAnimation {
                    property: "x"
                    to: 80
                    duration: 180
                    easing.type: Easing.InCubic
                }
                NumberAnimation {
                    property: "opacity"
                    to: 0
                    duration: 180
                }
            }
        }

        displaced: Transition {
            NumberAnimation {
                property: "y"
                duration: 200
                easing.type: Easing.OutCubic
            }
        }
    }
}
