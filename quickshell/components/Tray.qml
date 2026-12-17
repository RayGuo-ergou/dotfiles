pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.config

// System tray. Left-click activates (or opens the menu for menu-only items),
// right-click opens the menu, middle-click is the secondary action, scroll is
// passed to the app. Hover shows the app's name; apps asking for attention get a dot.
Module {
    id: root

    interactive: false
    horizontalPadding: 6
    spacing: 3
    visible: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items

        delegate: Rectangle {
            id: trayItem

            required property SystemTrayItem modelData
            readonly property bool needsAttention: modelData.status === Status.NeedsAttention
            // Themed "-symbolic" icons (e.g. fcitx5's input-keyboard-symbolic) are
            // single-colour glyphs drawn dark for light panels; GTK recolours them at
            // runtime, Qt doesn't. Tint them to the bar's text colour.
            readonly property bool symbolic: modelData.icon.startsWith("image://icon/") && modelData.icon.includes("-symbolic")

            implicitWidth: Theme.controlSize
            implicitHeight: Theme.controlSize
            radius: Theme.controlRadius
            color: trayMouse.containsMouse ? Theme.surface1 : "transparent"

            Behavior on color {
                ColorAnimation {
                    duration: Theme.animationDuration
                }
            }

            IconImage {
                anchors.centerIn: parent
                width: Theme.trayIconSize
                height: Theme.trayIconSize
                source: trayItem.modelData.icon
                asynchronous: true
                mipmap: true

                layer.enabled: trayItem.symbolic
                layer.effect: MultiEffect {
                    brightness: 1.0
                    colorization: 1.0
                    colorizationColor: Theme.text
                }
            }

            // attention dot (e.g. unread messages)
            Rectangle {
                visible: trayItem.needsAttention
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 3
                width: 7
                height: 7
                radius: 3.5
                color: Theme.red
                border.width: 1
                border.color: Theme.module
            }

            MouseArea {
                id: trayMouse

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
                // Negative grows the anchor rect: open 8px below the icon instead of over it.
                anchor.margins.bottom: -8
            }

            BarTooltip {
                target: trayItem
                shown: trayMouse.containsMouse && !menu.visible
                text: trayItem.modelData.tooltipTitle || trayItem.modelData.title || trayItem.modelData.id
            }
        }
    }
}
