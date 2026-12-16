import QtQuick
import QtQuick.Layouts
import "../config"

Rectangle {
    id: root

    default property alias content: contentRow.data
    property alias spacing: contentRow.spacing
    property int horizontalPadding: 12
    property bool interactive: true

    signal clicked(variant mouse)
    signal wheeled(int direction)

    implicitWidth: contentRow.implicitWidth + horizontalPadding * 2
    implicitHeight: Theme.moduleHeight
    radius: Theme.moduleRadius
    color: interactive && mouseArea.containsMouse ? Theme.surface0 : Theme.module
    border.width: 1
    border.color: interactive && mouseArea.containsMouse ? Theme.surface1 : Theme.moduleBorder

    Behavior on color {
        ColorAnimation {
            duration: Theme.animationDuration
        }
    }

    Behavior on border.color {
        ColorAnimation {
            duration: Theme.animationDuration
        }
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

        onClicked: function (mouse) {
            root.clicked(mouse);
        }
        onWheel: function (wheel) {
            const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
            if (delta === 0)
                return;
            root.wheeled(delta > 0 ? 1 : -1);
            wheel.accepted = true;
        }
    }

    RowLayout {
        id: contentRow

        width: implicitWidth
        height: implicitHeight
        anchors.centerIn: parent
        spacing: 8
    }
}
