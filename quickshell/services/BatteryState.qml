pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower

// Laptop battery state from UPower, plus low-battery warnings.
// `available` is false on desktops (no laptop battery) or without the UPower daemon,
// and the bar module hides itself in that case.
Singleton {
    id: root

    property int lowThreshold: 15
    property int criticalThreshold: 5

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool available: device.ready && device.isLaptopBattery
    readonly property int percent: Math.round(device.percentage * 100)
    readonly property bool pluggedIn: !UPower.onBattery
    readonly property bool charging: device.state === UPowerDeviceState.Charging || device.state === UPowerDeviceState.PendingCharge
    readonly property bool full: device.state === UPowerDeviceState.FullyCharged
    readonly property bool low: !pluggedIn && percent <= lowThreshold
    readonly property bool critical: !pluggedIn && percent <= criticalThreshold

    readonly property string icon: {
        const step = Math.min(10, Math.max(0, Math.round(percent / 10)));
        if (charging || full || pluggedIn)
            return ["󰢟", "󰢜", "󰂆", "󰂇", "󰂈", "󰢝", "󰂉", "󰢞", "󰂊", "󰂋", "󰂅"][step];
        return ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"][step];
    }

    readonly property string timeLabel: {
        if (full)
            return "Full";
        if (charging)
            return device.timeToFull > 0 ? `${formatDuration(device.timeToFull)} to full` : "Charging";
        if (pluggedIn)
            return "Plugged in";
        return device.timeToEmpty > 0 ? `${formatDuration(device.timeToEmpty)} left` : "";
    }

    function formatDuration(seconds) {
        const minutes = Math.round(seconds / 60);
        const hours = Math.floor(minutes / 60);
        return hours > 0 ? `${hours}h ${minutes % 60}m` : `${minutes}m`;
    }

    // ---- low-battery warnings (once per threshold per discharge) ----

    // Lowest threshold already warned about since the last time it was plugged in.
    property int warnedAt: 101

    // UPower updates properties one at a time; let them settle before judging,
    // so a half-updated state (e.g. 0% for a moment at startup) never warns.
    onPercentChanged: settle.restart()
    onPluggedInChanged: settle.restart()
    onAvailableChanged: settle.restart()

    Timer {
        id: settle

        interval: 2000
        onTriggered: root.checkLevel()
    }

    function checkLevel() {
        if (!available || pluggedIn) {
            warnedAt = 101;
            return;
        }
        if (percent <= criticalThreshold && warnedAt > criticalThreshold) {
            warnedAt = criticalThreshold;
            notify("critical", "Battery critically low", `${percent}% remaining. Plug in now.`);
        } else if (percent <= lowThreshold && warnedAt > lowThreshold) {
            warnedAt = lowThreshold;
            notify("normal", "Battery low", `${percent}% remaining${timeLabel.length > 0 ? ` (${timeLabel})` : ""}.`);
        }
    }

    function notify(urgency, summary, body) {
        Quickshell.execDetached(["notify-send", "--app-name=Battery", `--urgency=${urgency}`, "--icon=battery-caution", summary, body]);
    }
}
