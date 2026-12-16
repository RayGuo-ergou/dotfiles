import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import "../config"

Module {
    id: root

    readonly property MprisPlayer player: {
        const players = Mpris.players.values;
        for (const player of players) {
            if (player.isPlaying)
                return player;
        }
        return players.length > 0 ? players[0] : null;
    }

    visible: player !== null
    horizontalPadding: 6
    spacing: 4

    onClicked: function (mouse) {
        if (mouse.button === Qt.LeftButton && player !== null && player.canTogglePlaying)
            player.togglePlaying();
    }

    component MediaButton: Rectangle {
        id: button

        required property string icon
        signal clicked

        implicitWidth: Theme.controlSize
        implicitHeight: Theme.controlSize
        radius: Theme.controlRadius
        opacity: enabled ? 1 : 0.35
        color: enabled && buttonMouse.containsMouse ? Theme.surface1 : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: Theme.animationDuration
            }
        }

        BarText {
            anchors.centerIn: parent
            text: button.icon
            color: Theme.text
            font.pixelSize: Theme.fontSize
        }

        MouseArea {
            id: buttonMouse

            anchors.fill: parent
            enabled: button.enabled
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    MediaButton {
        icon: "󰒮"
        enabled: root.player !== null && root.player.canGoPrevious
        onClicked: root.player.previous()
    }

    MediaButton {
        icon: root.player !== null && root.player.isPlaying ? "󰏤" : "󰐊"
        enabled: root.player !== null && root.player.canTogglePlaying
        onClicked: root.player.togglePlaying()
    }

    BarText {
        text: "󰎈"
        color: root.player !== null && root.player.isPlaying ? Theme.mauve : Theme.overlay1
        font.pixelSize: Theme.fontSize + 1
    }

    BarText {
        Layout.preferredWidth: Math.min(implicitWidth, Theme.mediaTextWidth)
        elide: Text.ElideRight
        maximumLineCount: 1
        text: {
            if (root.player === null)
                return "";

            const title = root.player.trackTitle || root.player.identity;
            return root.player.trackArtist ? root.player.trackArtist + " • " + title : title;
        }
    }

    MediaButton {
        icon: "󰒭"
        enabled: root.player !== null && root.player.canGoNext
        onClicked: root.player.next()
    }
}
