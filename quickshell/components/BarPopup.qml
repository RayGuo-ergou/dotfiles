import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.config

PanelWindow {
    id: root

    required property QsWindow barWindow
    property string title: ""
    property alias headerActions: actionsRow.data
    default property alias content: body.data
    // Items that get key events first (Escape still closes if they don't accept it).
    property list<Item> keyTargets

    // Emitted on click outside, Escape or the close button. The owner hides the popup.
    signal closeRequested

    screen: barWindow !== null ? barWindow.screen : null
    exclusionMode: ExclusionMode.Ignore
    aboveWindows: true
    focusable: true
    color: "transparent"
    surfaceFormat.opaque: false
    implicitHeight: layout.implicitHeight + Theme.popupPadding * 2

    anchors.top: true
    margins.top: Theme.popupTop(screen)

    onVisibleChanged: grab.active = visible

    HyprlandFocusGrab {
        id: grab

        // The bar is included so its buttons can toggle the popup closed.
        windows: [root, root.barWindow]
        onCleared: root.closeRequested()
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.forwardTo: root.keyTargets
        Keys.onEscapePressed: root.closeRequested()
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.bar
        radius: Theme.popupRadius
        border.width: 1
        border.color: Theme.surface1
        clip: true

        ColumnLayout {
            id: layout

            anchors.fill: parent
            anchors.margins: Theme.popupPadding
            spacing: Theme.popupSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                BarText {
                    text: root.title
                    color: Theme.text
                    font.pixelSize: Theme.popupTitleSize
                    font.weight: Font.Bold
                }

                Item {
                    Layout.fillWidth: true
                }

                RowLayout {
                    id: actionsRow

                    spacing: 8
                }

                TextButton {
                    Layout.preferredWidth: Theme.buttonHeight
                    text: "×"
                    textSize: 22
                    onClicked: root.closeRequested()
                }
            }

            ColumnLayout {
                id: body

                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Theme.popupSpacing
            }
        }
    }
}
