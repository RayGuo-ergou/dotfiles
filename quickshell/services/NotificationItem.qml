import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// One notification as the shell sees it: live-bound to the server-side
// Notification, plus shell-only state (received time, popup countdown).
// Created and owned by NotificationState.
QtObject {
    id: root

    required property Notification notification
    // Default popup duration (ms) when the app doesn't ask for one.
    property int defaultTimeout: 6000

    readonly property int notificationId: notification !== null ? notification.id : -1
    readonly property date time: new Date()

    // Bound live to the notification, so replacements (same id, new text)
    // update in place. Frozen on close so the card can animate out intact.
    property string appName: notification?.appName || "Application"
    property string summary: notification?.summary ?? ""
    property string body: notification?.body ?? ""
    property string image: resolveIcon(notification?.image ?? "")
    property string appIcon: resolveAppIcon()
    property bool critical: notification?.urgency === NotificationUrgency.Critical
    property bool isTransient: notification !== null && notification.transient
    property var actions: collectActions()
    property bool hasDefaultAction: hasAction("default")

    // Popup (toast) state
    property bool popup: false
    property bool paused: false
    property int elapsed: 0
    readonly property int timeout: {
        const requested = notification?.expireTimeout ?? -1;
        if (requested > 0)
            return requested;
        if (requested === 0 || critical)
            return 0; // stays until dismissed
        return defaultTimeout;
    }
    readonly property real progress: timeout > 0 ? Math.min(1, elapsed / timeout) : 0

    signal closed
    // Summary or body changed (a replacement notification).
    signal updated

    function resolveIcon(icon) {
        // Quickshell wraps image-path icon names (notify-send -i) in this URL
        // without checking they exist, and a missing one renders as a
        // purple/black square rather than an error. Unwrap so it gets checked.
        const themePrefix = "image://icon/";
        if (icon.startsWith(themePrefix))
            return Quickshell.iconPath(icon.slice(themePrefix.length), true);
        if (icon.length === 0)
            return "";
        if (icon.startsWith("/") || icon.includes("://") || icon.startsWith("data:") || icon.startsWith("qrc:"))
            return icon;
        return Quickshell.iconPath(icon, true);
    }

    function resolveAppIcon() {
        // Re-run once desktop entries finish loading (they load asynchronously),
        // otherwise the first notification after startup keeps the bell.
        void DesktopEntries.applications.values.length;

        if (notification === null)
            return "";
        const direct = resolveIcon(notification.appIcon);
        if (direct.length > 0)
            return direct;

        let entry = null;
        if (notification.desktopEntry.length > 0)
            entry = DesktopEntries.byId(notification.desktopEntry);
        if (entry === null && notification.appName.length > 0)
            entry = DesktopEntries.heuristicLookup(notification.appName);
        return entry !== null ? resolveIcon(entry.icon) : "";
    }

    function hasAction(identifier) {
        for (const action of notification?.actions ?? []) {
            if (action.identifier === identifier)
                return true;
        }
        return false;
    }

    function collectActions() {
        const result = [];
        for (const action of notification?.actions ?? []) {
            if (action.identifier !== "default")
                result.push(action);
        }
        return result;
    }

    function showPopup() {
        elapsed = 0;
        paused = false;
        popup = true;
    }

    // Toast goes away; the notification stays in history (transient ones expire).
    function hidePopup() {
        popup = false;
        if (isTransient && notification !== null)
            notification.expire();
    }

    function dismiss() {
        popup = false;
        if (notification !== null)
            notification.dismiss();
    }

    function invoke(identifier) {
        popup = false;
        for (const action of notification?.actions ?? []) {
            if (action.identifier === identifier) {
                action.invoke(); // closes the notification unless it is resident
                return;
            }
        }
    }

    function invokeDefault() {
        invoke("default");
    }

    property Timer countdown: Timer {
        interval: 100
        repeat: true
        running: root.popup && root.timeout > 0 && !root.paused
        onTriggered: {
            root.elapsed += interval;
            if (root.elapsed >= root.timeout)
                root.hidePopup();
        }
    }

    property Connections server: Connections {
        target: root.notification

        function onSummaryChanged() {
            root.updated();
        }

        function onBodyChanged() {
            root.updated();
        }

        function onClosed() {
            // Break the bindings so the values survive the Notification object.
            root.appName = root.appName;
            root.summary = root.summary;
            root.body = root.body;
            root.image = root.image;
            root.appIcon = root.appIcon;
            root.critical = root.critical;
            root.isTransient = root.isTransient;
            root.actions = [];
            root.hasDefaultAction = false;
            root.popup = false;
            root.closed();
        }
    }
}
