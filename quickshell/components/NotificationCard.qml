pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "../config"
import "../services"

Rectangle {
    id: root

    required property var notification
    property bool toast: false
    property real swipeX: 0

    readonly property string iconSource: notification.appIcon

    implicitHeight: content.implicitHeight + 24
    height: implicitHeight
    color: Theme.base
    radius: Theme.moduleRadius
    border.width: 1
    border.color: notification.urgency === "critical" ? Theme.red : Theme.moduleBorder
    opacity: 1 - Math.min(0.7, swipeX / Math.max(1, width))
    transform: Translate {
        x: root.swipeX
    }

    MouseArea {
        anchors.fill: parent
        preventStealing: true
        cursorShape: root.notification.hasDefaultAction ? Qt.PointingHandCursor : Qt.ArrowCursor
        property real pressX: 0
        property bool dragged: false

        onPressed: function (mouse) {
            pressX = mouse.x;
            dragged = false;
            root.swipeX = 0;
        }
        onPositionChanged: function (mouse) {
            if (pressed) {
                root.swipeX = Math.max(0, mouse.x - pressX);
                if (root.swipeX > 5)
                    dragged = true;
            }
        }
        onReleased: {
            const shouldSwipe = root.swipeX > Math.min(70, root.width * 0.2);
            root.swipeX = 0;
            if (shouldSwipe) {
                if (root.toast)
                    NotificationState.hide(root.notification);
                else
                    NotificationState.dismiss(root.notification);
            }
        }
        onClicked: {
            if (!dragged && root.notification.hasDefaultAction)
                NotificationState.invokeDefault(root.notification);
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
            spacing: 10

            Rectangle {
                Layout.preferredWidth: 46
                Layout.preferredHeight: 46
                Layout.alignment: Qt.AlignTop
                color: Theme.surface0
                radius: 12

                IconImage {
                    id: icon

                    anchors.centerIn: parent
                    width: 34
                    height: 34
                    source: root.iconSource
                    visible: root.iconSource.length > 0 && status !== Image.Error
                    asynchronous: false
                    mipmap: true
                }

                BarText {
                    anchors.centerIn: parent
                    visible: !icon.visible
                    text: "󰂜"
                    color: Theme.blue
                    font.pixelSize: 22
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: 2

                BarText {
                    Layout.fillWidth: true
                    text: root.notification.appName || "Notification"
                    color: root.notification.urgency === "critical" ? Theme.red : Theme.blue
                    font.pixelSize: Theme.fontSizeSmall
                    elide: Text.ElideRight
                }

                BarText {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: root.notification.summary
                    color: Theme.text
                    font.pixelSize: Theme.fontSize
                    font.weight: Font.DemiBold
                    textFormat: Text.PlainText
                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }

                BarText {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: root.notification.body
                    color: Theme.subtext1
                    font.pixelSize: Theme.fontSizeSmall
                    textFormat: Text.PlainText
                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                    maximumLineCount: 4
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                Layout.alignment: Qt.AlignTop
                color: closeMouse.containsMouse ? Theme.red : Theme.surface0
                radius: 8

                BarText {
                    anchors.centerIn: parent
                    text: "×"
                    color: closeMouse.containsMouse ? Theme.crust : Theme.subtext1
                    font.pixelSize: 20
                }

                MouseArea {
                    id: closeMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: NotificationState.dismiss(root.notification)
                }
            }
        }

        Flow {
            Layout.fillWidth: true
            visible: actionRepeater.count > 0
            spacing: 6

            Repeater {
                id: actionRepeater

                model: root.notification.actions

                delegate: Rectangle {
                    id: action

                    required property var modelData

                    width: actionLabel.implicitWidth + 18
                    height: 30
                    color: actionMouse.containsMouse ? Theme.surface1 : Theme.surface0
                    radius: 8
                    border.width: 1
                    border.color: Theme.moduleBorder

                    BarText {
                        id: actionLabel

                        anchors.centerIn: parent
                        text: action.modelData.text
                        color: Theme.text
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    MouseArea {
                        id: actionMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: NotificationState.invoke(root.notification, action.modelData.identifier)
                    }
                }
            }
        }
    }

    Timer {
        interval: {
            if (root.notification.expireTimeout > 0)
                return Math.round(root.notification.expireTimeout);
            if (root.notification.expireTimeout === 0 || root.notification.urgency === "critical")
                return 0;
            return 6000;
        }
        running: root.toast && root.visible && interval > 0
        onTriggered: NotificationState.hide(root.notification)
    }
}
