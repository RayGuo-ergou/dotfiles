pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.config
import qs.services

// A single notification. `toast: true` for popups: swipe/× only hide the toast
// (it stays in history), hovering pauses the countdown, and a progress bar shows
// the time left. In history, swipe/× dismiss it for good. When `stacked` (the
// front card of a collapsed group) a click expands the group instead of
// running the default action.
Rectangle {
    id: root

    required property NotificationItem item
    property bool toast: false
    property bool expanded: false
    property bool stacked: false
    property real swipeX: 0

    signal expandRequested

    readonly property bool hasImage: item.image.length > 0
    readonly property bool hasAppIcon: item.appIcon.length > 0

    function close() {
        if (toast)
            item.hidePopup();
        else
            item.dismiss();
    }

    implicitHeight: content.implicitHeight + 24
    height: implicitHeight
    color: toast ? Theme.bar : Theme.base
    radius: Theme.moduleRadius
    border.width: 1
    border.color: item.critical ? Theme.red : toast ? Theme.surface1 : Theme.moduleBorder
    opacity: 1 - Math.min(0.7, swipeX / Math.max(1, width))
    clip: true
    transform: Translate {
        x: root.swipeX
    }

    Behavior on implicitHeight {
        NumberAnimation {
            duration: Theme.animationDuration
            easing.type: Easing.OutCubic
        }
    }

    HoverHandler {
        id: hover

        onHoveredChanged: {
            if (root.toast)
                root.item.paused = hovered;
        }
    }

    // Click = default action, drag right = close.
    MouseArea {
        anchors.fill: parent
        preventStealing: true
        cursorShape: root.stacked || root.item.hasDefaultAction ? Qt.PointingHandCursor : Qt.ArrowCursor
        property real pressX: 0
        property bool dragged: false

        onPressed: function (mouse) {
            pressX = mouse.x;
            dragged = false;
        }
        onPositionChanged: function (mouse) {
            if (!pressed)
                return;
            root.swipeX = Math.max(0, mouse.x - pressX);
            if (root.swipeX > 5)
                dragged = true;
        }
        onReleased: {
            const shouldClose = root.swipeX > Math.min(80, root.width * 0.25);
            root.swipeX = 0;
            if (shouldClose)
                root.close();
        }
        onClicked: {
            if (dragged)
                return;
            if (root.stacked)
                root.expandRequested();
            else if (root.item.hasDefaultAction)
                root.item.invokeDefault();
        }
        onCanceled: {
            dragged = false;
            root.swipeX = 0;
        }
    }

    ColumnLayout {
        id: content

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            // ---- image / icon ----
            Item {
                Layout.preferredWidth: 48
                Layout.preferredHeight: 48
                Layout.alignment: Qt.AlignTop

                // Notification image (screenshots, album art, avatars) as the main visual.
                ClippingRectangle {
                    anchors.fill: parent
                    visible: root.hasImage && image.status !== Image.Error
                    radius: 12
                    color: Theme.surface0

                    Image {
                        id: image

                        anchors.fill: parent
                        source: root.item.image
                        fillMode: Image.PreserveAspectCrop
                        sourceSize.width: 96
                        sourceSize.height: 96
                        asynchronous: true
                        cache: false
                    }
                }

                // App icon: full size when there is no image, a small badge when there is.
                Rectangle {
                    readonly property bool badge: root.hasImage && image.status !== Image.Error

                    visible: !badge || root.hasAppIcon
                    width: badge ? 22 : parent.width
                    height: width
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.rightMargin: badge ? -4 : 0
                    anchors.bottomMargin: badge ? -4 : 0
                    radius: badge ? 11 : 12
                    color: badge ? Theme.base : Theme.surface0
                    border.width: badge ? 2 : 0
                    border.color: root.color

                    IconImage {
                        id: appIcon

                        anchors.centerIn: parent
                        width: parent.badge ? 14 : 30
                        height: width
                        source: root.item.appIcon
                        visible: root.hasAppIcon && status !== Image.Error
                        asynchronous: true
                        mipmap: true
                    }

                    BarText {
                        anchors.centerIn: parent
                        visible: !appIcon.visible
                        text: root.item.critical ? "󰀦" : "󰂜"
                        color: root.item.critical ? Theme.red : Theme.blue
                        font.pixelSize: parent.badge ? 11 : 22
                    }
                }
            }

            // ---- text ----
            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: 2

                // Toasts: "App · time" above the summary.
                RowLayout {
                    Layout.fillWidth: true
                    visible: root.toast
                    spacing: 6

                    BarText {
                        Layout.fillWidth: true
                        text: root.item.appName
                        color: root.item.critical ? Theme.red : Theme.blue
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }

                    BarText {
                        text: NotificationState.timeLabel(root.item.time)
                        color: Theme.overlay1
                        font.pixelSize: 12
                    }
                }

                // In the centre the group header names the app, so the time sits beside the summary.
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    BarText {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: root.item.summary
                        color: Theme.text
                        font.pixelSize: Theme.fontSize - 1
                        font.weight: Font.DemiBold
                        textFormat: Text.PlainText
                        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        maximumLineCount: root.expanded ? 6 : 2
                        elide: Text.ElideRight
                    }

                    BarText {
                        Layout.alignment: Qt.AlignTop
                        visible: !root.toast
                        text: NotificationState.timeLabel(root.item.time)
                        color: Theme.overlay1
                        font.pixelSize: 12
                    }
                }

                BarText {
                    id: bodyText

                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: root.item.body
                    color: Theme.subtext1
                    font.pixelSize: Theme.fontSizeSmall - 1
                    textFormat: Text.PlainText
                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                    maximumLineCount: root.expanded ? 30 : 3
                    elide: Text.ElideRight
                }

                BarText {
                    visible: bodyText.truncated || root.expanded
                    text: root.expanded ? "Show less" : "Show more"
                    color: Theme.lavender
                    font.pixelSize: 12
                    font.weight: Font.DemiBold

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -4
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.expanded = !root.expanded
                    }
                }
            }

            // ---- close ----
            Rectangle {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                Layout.alignment: Qt.AlignTop
                radius: 13
                color: closeMouse.containsMouse ? Theme.red : "transparent"
                opacity: hover.hovered || root.toast ? 1 : 0.5

                BarText {
                    anchors.centerIn: parent
                    text: "×"
                    color: closeMouse.containsMouse ? Theme.crust : Theme.subtext1
                    font.pixelSize: 18
                }

                MouseArea {
                    id: closeMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.close()
                }
            }
        }

        // ---- actions ----
        RowLayout {
            Layout.fillWidth: true
            visible: actionRepeater.count > 0
            spacing: 6

            Repeater {
                id: actionRepeater

                model: root.item.actions

                delegate: TextButton {
                    required property var modelData

                    Layout.fillWidth: true
                    implicitHeight: 30
                    text: modelData.text
                    onClicked: root.item.invoke(modelData.identifier)
                }
            }
        }
    }

    // ---- countdown bar (toasts) ----
    Rectangle {
        visible: root.toast && root.item.timeout > 0
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: root.radius / 2
        height: 2
        width: (parent.width - root.radius) * (1 - root.item.progress)
        radius: 1
        color: root.item.critical ? Theme.red : Theme.blue
        opacity: root.item.paused ? 0.4 : 0.8

        Behavior on width {
            NumberAnimation {
                duration: 100
            }
        }
    }
}
