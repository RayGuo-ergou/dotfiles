import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.config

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

    component AudioControl: Rectangle {
        id: control

        required property PwNode node
        required property bool microphone
        // Compact: icon only (used for the mic); the level is in the tooltip.
        property bool compact: false
        readonly property string deviceName: node?.description || node?.nickname || node?.name || ""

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
                visible: !control.compact
                // Fixed width (fits "100%"), so 9% -> 10% -> 100% never shifts the bar.
                Layout.preferredWidth: percentMetrics.width
                text: control.audio !== null ? control.percent + "%" : "--"
                color: control.muted ? Theme.red : Theme.text
                font.pixelSize: Theme.fontSizeSmall

                TextMetrics {
                    id: percentMetrics

                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    font.weight: Font.Medium
                    text: "100%"
                }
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
                // Unmute the speaker when turning it up; never silently unmute the mic.
                if (!control.microphone)
                    control.audio.muted = false;
                wheel.accepted = true;
            }
        }

        BarTooltip {
            target: control
            shown: audioMouse.containsMouse
            text: {
                const what = control.microphone ? "Microphone" : "Output";
                const level = control.audio === null ? "unavailable" : control.muted ? "muted" : `${control.percent}%`;
                return control.deviceName.length > 0 ? `${what} · ${level}\n${control.deviceName}` : `${what} · ${level}`;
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
        compact: true
    }

    Rectangle {
        id: settingsButton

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
            onClicked: Quickshell.execDetached(["pavucontrol"])
        }

        BarTooltip {
            target: settingsButton
            shown: settingsMouse.containsMouse
            text: "Sound settings"
        }
    }
}
