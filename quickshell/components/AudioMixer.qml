pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.config

// Per-app volume mixer, opened by right-clicking the speaker (outputs) or the mic
// (inputs) in the volume module.
//
// - devices: pick the default output/input (only shown with more than one)
// - device row: master volume and mute for the current default device
// - app rows: volume and mute for each app playing (or recording) audio
// Scroll over any row for ±5%.
BarPopup {
    id: root

    // false: speakers and apps playing audio; true: microphones and apps recording.
    property bool input: false
    // Distance from the screen's right edge, so the panel lines up with the bar module.
    property int rightOffset: Theme.popupEdgeMargin

    // App playback streams are Stream/Output/Audio, which Quickshell reports as sinks
    // (they receive audio from the app); recording streams are Stream/Input/Audio.
    readonly property var audioNodes: (Pipewire.nodes?.values ?? []).filter(node => node.audio !== null)
    readonly property var devices: audioNodes.filter(node => !node.isStream && node.isSink === !input)
    readonly property var apps: audioNodes.filter(node => node.isStream && node.isSink === !input)
    readonly property PwNode defaultDevice: input ? Pipewire.defaultAudioSource : Pipewire.defaultAudioSink

    title: input ? "Microphone" : "Volume mixer"
    implicitWidth: 420
    anchors.right: true
    margins.right: rightOffset

    PwObjectTracker {
        objects: root.visible ? root.devices.concat(root.apps) : []
    }

    function nodeName(node) {
        const props = node?.properties ?? {};
        return props["application.name"] || node?.description || node?.nickname || node?.name || "Unknown";
    }

    // Finds an icon for an app stream. Apps describe themselves inconsistently:
    // pipewire-pulse clients (Firefox, Chromium, Electron) use the PulseAudio key
    // application.icon_name, native clients use application.icon-name, Flatpaks
    // carry an app id, and many set no icon at all (Zen, Discord). So try every
    // hint, first as an icon name and then through the desktop entries.
    function appIcon(node) {
        // Re-run once desktop entries finish loading (they load asynchronously).
        void DesktopEntries.applications.values.length;

        const props = node?.properties ?? {};
        const hints = [props["application.icon-name"], props["application.icon_name"], props["pipewire.access.portal.app_id"], props["application.id"], props["application.process.binary"], props["application.name"], node?.name];
        const names = [];
        for (const hint of hints) {
            if (!hint)
                continue;
            const name = String(hint);
            // "zen-bin" -> "zen", "firefox.instance_1" -> "firefox"
            const short = name.replace(/-bin$/, "").replace(/\.instance.*$/, "");
            for (const candidate of [name, name.toLowerCase(), short.toLowerCase()])
                if (!names.includes(candidate))
                    names.push(candidate);
        }

        for (const name of names) {
            const path = Quickshell.iconPath(name, true);
            if (path.length > 0)
                return path;
        }
        for (const name of names) {
            const entry = DesktopEntries.byId(name) ?? DesktopEntries.heuristicLookup(name);
            if (entry && entry.icon.length > 0) {
                const path = Quickshell.iconPath(entry.icon, true);
                if (path.length > 0)
                    return path;
            }
        }
        return "";
    }

    function setDefault(node) {
        if (input)
            Pipewire.preferredDefaultAudioSource = node;
        else
            Pipewire.preferredDefaultAudioSink = node;
    }

    // Thin draggable bar (0..1).
    component SlimSlider: Item {
        id: slider

        property real value: 0
        property color fillColor: Theme.blue
        readonly property bool dragging: sliderMouse.pressed
        property real dragValue: 0
        readonly property real shown: dragging ? dragValue : Math.min(1, value)

        signal moved(real value)

        implicitHeight: 18

        Rectangle {
            id: track

            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: sliderMouse.containsMouse || slider.dragging ? 6 : 4
            radius: height / 2
            color: Theme.surface1

            Rectangle {
                width: Math.max(track.height, track.width * slider.shown)
                height: parent.height
                radius: parent.radius
                color: slider.fillColor
            }
        }

        Rectangle {
            visible: sliderMouse.containsMouse || slider.dragging
            x: track.width * slider.shown - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: 14
            height: 14
            radius: 7
            color: Theme.text
        }

        MouseArea {
            id: sliderMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            preventStealing: true

            function valueAt(x) {
                return Math.max(0, Math.min(1, x / width));
            }

            onPressed: mouse => {
                slider.dragValue = valueAt(mouse.x);
                slider.moved(slider.dragValue);
            }
            onPositionChanged: mouse => {
                if (pressed) {
                    slider.dragValue = valueAt(mouse.x);
                    slider.moved(slider.dragValue);
                }
            }
        }
    }

    // One volume row: icon (click = mute), name + detail, slider, percentage.
    component VolumeRow: Rectangle {
        id: row

        required property PwNode node
        property string label: root.nodeName(node)
        property string detail: ""
        property string iconSource: ""
        property string glyph: "󰕾"
        property color accent: Theme.blue

        readonly property PwNodeAudio audio: node?.audio ?? null
        readonly property bool muted: audio?.muted ?? false
        readonly property int percent: Math.round((audio?.volume ?? 0) * 100)

        Layout.fillWidth: true
        implicitHeight: rowLayout.implicitHeight + 16
        radius: Theme.moduleRadius
        color: rowHover.hovered ? Theme.surface0 : "transparent"

        HoverHandler {
            id: rowHover
        }

        // scroll anywhere on the row
        WheelHandler {
            onWheel: function (event) {
                if (row.audio === null)
                    return;
                const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.pixelDelta.y;
                if (delta === 0)
                    return;
                row.audio.volume = Math.max(0, Math.min(1, row.audio.volume + (delta > 0 ? 0.05 : -0.05)));
            }
        }

        RowLayout {
            id: rowLayout

            anchors.fill: parent
            anchors.margins: 8
            spacing: 10

            // icon doubles as the mute toggle
            Rectangle {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                radius: Theme.buttonRadius
                color: muteMouse.containsMouse ? Theme.surface1 : Theme.surface0

                Image {
                    id: appIcon

                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    visible: row.iconSource.length > 0 && status === Image.Ready
                    source: row.iconSource
                    sourceSize.width: 44
                    sourceSize.height: 44
                    asynchronous: true
                    opacity: row.muted ? 0.35 : 1
                }

                BarText {
                    anchors.centerIn: parent
                    visible: !appIcon.visible
                    text: row.glyph
                    color: row.muted ? Theme.overlay1 : row.accent
                    font.pixelSize: 18
                }

                // muted badge
                Rectangle {
                    visible: row.muted
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: -3
                    width: 16
                    height: 16
                    radius: 8
                    color: Theme.red
                    border.width: 2
                    border.color: Theme.bar

                    BarText {
                        anchors.centerIn: parent
                        text: "×"
                        color: Theme.crust
                        font.pixelSize: 11
                        font.weight: Font.Bold
                    }
                }

                MouseArea {
                    id: muteMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (row.audio !== null)
                            row.audio.muted = !row.audio.muted;
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    BarText {
                        Layout.fillWidth: true
                        text: row.label
                        color: row.muted ? Theme.overlay1 : Theme.text
                        font.pixelSize: Theme.fontSizeSmall
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }

                    BarText {
                        text: row.muted ? "muted" : `${row.percent}%`
                        color: row.muted ? Theme.red : Theme.subtext1
                        font.pixelSize: 12
                    }
                }

                BarText {
                    Layout.fillWidth: true
                    visible: row.detail.length > 0
                    text: row.detail
                    color: Theme.overlay1
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }

                SlimSlider {
                    Layout.fillWidth: true
                    value: row.audio?.volume ?? 0
                    fillColor: row.muted ? Theme.surface2 : row.accent
                    onMoved: value => {
                        if (row.audio !== null)
                            row.audio.volume = value;
                    }
                }
            }
        }
    }

    // ---- devices (only when there is a choice) ----
    ColumnLayout {
        Layout.fillWidth: true
        visible: root.devices.length > 1
        spacing: 4

        BarText {
            text: root.input ? "Input device" : "Output device"
            color: Theme.overlay1
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }

        Repeater {
            model: root.devices

            delegate: Rectangle {
                id: deviceOption

                required property PwNode modelData
                readonly property bool selected: modelData === root.defaultDevice

                Layout.fillWidth: true
                implicitHeight: 32
                radius: Theme.buttonRadius
                color: selected ? Theme.surface1 : deviceMouse.containsMouse ? Theme.surface0 : "transparent"
                border.width: selected ? 1 : 0
                border.color: Theme.blue

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    BarText {
                        text: deviceOption.selected ? "󰄬" : (root.input ? "󰍬" : "󰓃")
                        color: deviceOption.selected ? Theme.blue : Theme.subtext1
                        font.pixelSize: 14
                    }

                    BarText {
                        Layout.fillWidth: true
                        text: deviceOption.modelData.description || deviceOption.modelData.nickname || deviceOption.modelData.name
                        color: deviceOption.selected ? Theme.text : Theme.subtext1
                        font.pixelSize: Theme.fontSizeSmall
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    id: deviceMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.setDefault(deviceOption.modelData)
                }
            }
        }
    }

    // ---- current device ----
    VolumeRow {
        visible: root.defaultDevice !== null
        node: root.defaultDevice
        label: root.defaultDevice?.description || root.defaultDevice?.nickname || root.defaultDevice?.name || ""
        detail: root.input ? "Microphone level" : "Device volume"
        glyph: root.input ? "󰍬" : "󰕾"
        accent: root.input ? Theme.teal : Theme.blue
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Theme.moduleBorder
    }

    // ---- apps ----
    BarText {
        text: root.input ? "Apps using the microphone" : "Apps"
        color: Theme.overlay1
        font.pixelSize: 12
        font.weight: Font.DemiBold
    }

    Repeater {
        model: root.apps

        delegate: VolumeRow {
            required property PwNode modelData

            node: modelData
            detail: {
                const props = modelData.properties ?? {};
                const media = props["media.name"] || "";
                return media !== root.nodeName(modelData) ? media : "";
            }
            iconSource: root.appIcon(modelData)
            glyph: root.input ? "󰍬" : "󰀻"
            accent: root.input ? Theme.teal : Theme.lavender
        }
    }

    BarText {
        Layout.fillWidth: true
        Layout.topMargin: 4
        Layout.bottomMargin: 4
        visible: root.apps.length === 0
        horizontalAlignment: Text.AlignHCenter
        text: root.input ? "No apps are using the microphone" : "No apps are playing audio"
        color: Theme.overlay1
        font.pixelSize: Theme.fontSizeSmall
    }
}
