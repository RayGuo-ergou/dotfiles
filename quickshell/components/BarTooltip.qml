import QtQuick
import Quickshell
import qs.config

// Small label that appears below a bar item after a short hover. It is its own
// popup window, so it never changes the bar's layout.
//
//   BarTooltip { target: someItem; shown: someMouseArea.containsMouse; text: "..." }
PopupWindow {
    id: root

    required property Item target
    property string text: ""
    property bool shown: false

    property bool ready: false

    anchor.item: target
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.bottom: -8
    implicitWidth: label.implicitWidth + 18
    implicitHeight: label.implicitHeight + 10
    color: "transparent"
    visible: ready && shown && text.length > 0

    onShownChanged: {
        if (shown) {
            delay.restart();
        } else {
            delay.stop();
            ready = false;
        }
    }

    Timer {
        id: delay

        interval: 450
        onTriggered: root.ready = true
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.controlRadius
        color: Theme.bar
        border.width: 1
        border.color: Theme.surface1

        BarText {
            id: label

            anchors.centerIn: parent
            horizontalAlignment: Text.AlignHCenter
            text: root.text
            color: Theme.text
            font.pixelSize: Theme.fontSizeSmall
        }
    }
}
