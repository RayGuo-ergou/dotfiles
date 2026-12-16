import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Services.Pipewire
import "../config"

Module {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    interactive: false
    horizontalPadding: 6
    spacing: 4

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    Process {
        id: pavucontrol

        command: ["pavucontrol"]
        running: false
    }

    component AudioControl: Rectangle {
        id: control

        required property PwNode node
        required property bool microphone

        readonly property PwNodeAudio audio: node !== null && node.audio !== null ? node.audio : null
        readonly property int percent: audio !== null ? Math.round(audio.volume * 100) : 0
        readonly property bool muted: audio !== null && audio.muted
        readonly property string icon: {
            if (microphone)
                return muted ? "󰍭" : "󰍬";
            if (muted)
                return "󰖁";
            if (percent < 34)
                return "󰕿";
            if (percent < 67)
                return "󰖀";
            return "󰕾";
        }

        implicitWidth: controlRow.implicitWidth + 12
        implicitHeight: Theme.controlSize
        radius: Theme.controlRadius
        opacity: audio !== null ? 1 : 0.4
        color: audio !== null && audioMouse.containsMouse ? Theme.surface1 : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: Theme.animationDuration
            }
        }

        RowLayout {
            id: controlRow

            width: implicitWidth
            height: implicitHeight
            anchors.centerIn: parent
            spacing: 5

            BarText {
                text: control.icon
                color: control.muted ? Theme.red : control.microphone ? Theme.teal : Theme.blue
                font.pixelSize: Theme.fontSize + 1
            }

            BarText {
                text: control.audio !== null ? control.percent + "%" : "--"
                color: control.muted ? Theme.red : Theme.text
                font.pixelSize: Theme.fontSizeSmall
            }
        }

        MouseArea {
            id: audioMouse

            anchors.fill: parent
            enabled: control.audio !== null
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor

            onClicked: control.audio.muted = !control.audio.muted
            onWheel: function (wheel) {
                const delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.pixelDelta.y;
                if (delta === 0)
                    return;
                const step = delta > 0 ? 0.05 : -0.05;
                control.audio.volume = Math.max(0, Math.min(1, control.audio.volume + step));
                control.audio.muted = false;
                wheel.accepted = true;
            }
        }
    }

    AudioControl {
        node: root.sink
        microphone: false
    }

    Rectangle {
        implicitWidth: 1
        implicitHeight: 16
        color: Theme.surface1
    }

    AudioControl {
        node: root.source
        microphone: true
    }

    Rectangle {
        implicitWidth: Theme.controlSize
        implicitHeight: Theme.controlSize
        radius: Theme.controlRadius
        color: settingsMouse.containsMouse ? Theme.surface1 : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: Theme.animationDuration
            }
        }

        BarText {
            anchors.centerIn: parent
            text: "󰒓"
            color: settingsMouse.containsMouse ? Theme.lavender : Theme.subtext1
            font.pixelSize: Theme.fontSize
        }

        MouseArea {
            id: settingsMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pavucontrol.running = true
        }
    }
}
