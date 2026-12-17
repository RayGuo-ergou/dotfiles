import QtQuick
import qs.config

// Bordered text/glyph button used in popup headers and toolbars.
Rectangle {
    id: root

    required property string text
    property int textSize: Theme.fontSizeSmall
    property int padding: 20

    signal clicked

    implicitWidth: label.implicitWidth + padding
    implicitHeight: Theme.buttonHeight
    color: mouse.containsMouse ? Theme.surface1 : Theme.surface0
    radius: Theme.buttonRadius
    border.width: 1
    border.color: Theme.moduleBorder

    Behavior on color {
        ColorAnimation {
            duration: Theme.animationDuration
        }
    }

    BarText {
        id: label

        anchors.centerIn: parent
        text: root.text
        color: Theme.text
        font.pixelSize: root.textSize
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
