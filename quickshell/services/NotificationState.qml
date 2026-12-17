pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Notifications

// Notification daemon: owns the server, the history, popups and DND.
//
// IPC (bind these in Hyprland):
//   qs ipc call notifications toggle      open/close the centre on the focused monitor
//   qs ipc call notifications toggleDnd
//   qs ipc call notifications clear
//   qs ipc call notifications dismissLatest
Singleton {
    id: root

    property int maxHistory: 50
    property int maxPopups: 4
    property int defaultTimeout: 6000
    // Critical notifications still pop up while DND is on.
    property bool criticalBypassesDnd: true
    // Don't pop up normal notifications over a fullscreen window.
    property bool quietWhenFullscreen: true

    property bool dnd: false
    // Name of the screen whose notification centre is open, "" when closed.
    property string openScreen: ""
    readonly property bool open: openScreen !== ""

    // Newest first. Includes transient notifications while they are popped up.
    property list<NotificationItem> items: []
    readonly property var history: items.filter(item => !item.isTransient)
    readonly property var popups: items.filter(item => item.popup).slice(0, maxPopups)
    readonly property int count: history.length
    readonly property var groups: buildGroups(history)

    // Ticks so relative times ("5m") stay fresh.
    property date now: new Date()

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    NotificationServer {
        id: server

        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: false
        bodyImagesSupported: false
        bodyHyperlinksSupported: false
        imageSupported: true
        persistenceSupported: true
        actionIconsSupported: false
        inlineReplySupported: false
        keepOnReload: true

        onNotification: notification => root.receive(notification)
    }

    property Component itemComponent: Component {
        NotificationItem {}
    }

    IpcHandler {
        target: "notifications"

        function toggle(): void {
            root.toggleCenter(Hyprland.focusedMonitor?.name ?? "");
        }

        function open(): void {
            if (!root.open)
                root.toggleCenter(Hyprland.focusedMonitor?.name ?? "");
        }

        function close(): void {
            root.closeCenter();
        }

        function toggleDnd(): void {
            root.toggleDnd();
        }

        function isDnd(): bool {
            return root.dnd;
        }

        function clear(): void {
            root.clear();
        }

        function dismissLatest(): void {
            if (root.items.length > 0)
                root.items[0].dismiss();
        }

        function count(): int {
            return root.count;
        }
    }

    function fullscreenActive() {
        return Hyprland.focusedMonitor?.activeWorkspace?.hasFullscreen ?? false;
    }

    function shouldAlert(item) {
        if (open)
            return false;
        if (item.critical && criticalBypassesDnd)
            return true;
        return !dnd && !(quietWhenFullscreen && fullscreenActive());
    }

    function receive(notification) {
        const alert = !notification.lastGeneration && root.shouldAlert({
            critical: notification.urgency === NotificationUrgency.Critical
        });

        // A transient notification nobody will see is dropped straight away.
        if (notification.transient && !alert)
            return;
        notification.tracked = true;

        const item = itemComponent.createObject(root, {
            notification: notification,
            defaultTimeout: Qt.binding(() => root.defaultTimeout)
        });
        item.closed.connect(() => root.remove(item));
        item.updated.connect(() => {
            if (root.shouldAlert(item))
                item.showPopup();
        });

        root.items = [item].concat(root.items);
        if (alert)
            item.showPopup();
        trimHistory();
    }

    function remove(item) {
        root.items = root.items.filter(other => other !== item);
        // Let delegates finish their remove animation before the object goes.
        item.destroy(1000);
    }

    function trimHistory() {
        const extra = history.slice(maxHistory);
        for (const item of extra)
            item.dismiss();
    }

    function buildGroups(list) {
        const groups = [];
        const byApp = new Map();
        for (const item of list) {
            let group = byApp.get(item.appName);
            if (group === undefined) {
                group = {
                    appName: item.appName,
                    items: []
                };
                byApp.set(item.appName, group);
                groups.push(group);
            }
            group.items.push(item);
        }
        return groups;
    }

    function timeLabel(time) {
        const minutes = Math.floor((root.now - time) / 60000);
        if (minutes < 1)
            return "now";
        if (minutes < 60)
            return `${minutes}m`;
        const hours = Math.floor(minutes / 60);
        if (hours < 24)
            return `${hours}h`;
        return hours < 48 ? "yesterday" : Qt.formatDate(time, "d MMM");
    }

    function toggleCenter(screenName) {
        if (root.openScreen === screenName) {
            root.closeCenter();
            return;
        }
        root.openScreen = screenName;
        for (const item of root.popups)
            item.hidePopup();
    }

    function closeCenter() {
        root.openScreen = "";
    }

    function toggleDnd() {
        root.dnd = !root.dnd;
        if (!root.dnd)
            return;
        for (const item of root.popups) {
            if (!(item.critical && root.criticalBypassesDnd))
                item.hidePopup();
        }
    }

    function dismissGroup(group) {
        for (const item of [...group.items])
            item.dismiss();
    }

    function clear() {
        for (const item of [...root.items]) {
            if (item.isTransient)
                item.hidePopup();
            else
                item.dismiss();
        }
    }
}
