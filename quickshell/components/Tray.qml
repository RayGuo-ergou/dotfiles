import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../config"

Module {
    id: root

    interactive: false
    horizontalPadding: 6
    spacing: 3
    visible: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items

        delegate: Item {
            id: trayItem

            required property var modelData

            implicitWidth: Theme.controlSize
            implicitHeight: Theme.controlSize

            IconImage {
                anchors.centerIn: parent
                width: Theme.trayIconSize
                height: Theme.trayIconSize
                source: trayItem.modelData.icon
                asynchronous: true
                mipmap: true
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

                onClicked: function (mouse) {
                    const item = trayItem.modelData;
                    if (mouse.button === Qt.MiddleButton) {
                        item.secondaryActivate();
                    } else if (mouse.button === Qt.RightButton || item.onlyMenu) {
                        if (item.hasMenu)
                            menu.open();
                    } else {
                        item.activate();
                    }
                }

                onWheel: function (wheel) {
                    const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
                    if (delta !== 0)
                        trayItem.modelData.scroll(delta, false);
                    wheel.accepted = true;
                }
            }

            QsMenuAnchor {
                id: menu

                menu: trayItem.modelData.hasMenu ? trayItem.modelData.menu : null
                anchor.item: trayItem
                anchor.edges: Edges.Bottom | Edges.Right
                anchor.gravity: Edges.Bottom | Edges.Left
                anchor.margins.bottom: 6
            }
        }
    }
}
