pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

QtObject {
    id: root

    property bool open: false
    property var anchorItem: null
    property bool dnd: false
    property var history: []
    property var toasts: []

    readonly property int count: history.length
    readonly property var groups: buildGroups(history)

    property NotificationServer server: NotificationServer {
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

        onNotification: function (notification) {
            root.receive(notification);
        }
    }

    function urgencyName(urgency) {
        if (urgency === NotificationUrgency.Critical)
            return "critical";
        if (urgency === NotificationUrgency.Low)
            return "low";
        return "normal";
    }

    function resolveIconPath(icon) {
        if (icon.length === 0)
            return "";
        if (icon.startsWith("/") || icon.includes("://") || icon.startsWith("data:") || icon.startsWith("qrc:"))
            return icon;
        return Quickshell.iconPath(icon, true);
    }

    function resolveAppIcon(source) {
        const image = resolveIconPath(source.image);
        if (image.length > 0)
            return image;

        const appIcon = resolveIconPath(source.appIcon);
        if (appIcon.length > 0)
            return appIcon;

        let entry = null;
        if (source.desktopEntry.length > 0)
            entry = DesktopEntries.byId(source.desktopEntry);
        if (entry === null && source.appName.length > 0)
            entry = DesktopEntries.heuristicLookup(source.appName);

        return entry !== null ? resolveIconPath(entry.icon) : "";
    }

    function wrap(source) {
        const actions = [];
        let hasDefaultAction = false;
        for (const action of source.actions) {
            if (action.identifier === "default") {
                hasDefaultAction = true;
            } else {
                actions.push({
                    identifier: action.identifier,
                    text: action.text
                });
            }
        }

        return {
            id: source.id,
            appName: source.appName || "Application",
            appIcon: resolveAppIcon(source),
            summary: source.summary,
            body: source.body,
            urgency: urgencyName(source.urgency),
            actions: actions,
            hasDefaultAction: hasDefaultAction,
            expireTimeout: source.expireTimeout,
            transient: source.transient,
            source: source
        };
    }

    function refreshNotification(source, showToast) {
        let replacement = null;
        for (const item of root.history) {
            if (item.source === source) {
                replacement = wrap(source);
                break;
            }
        }
        if (replacement === null) {
            for (const item of root.toasts) {
                if (item.source === source) {
                    replacement = wrap(source);
                    break;
                }
            }
        }
        if (replacement === null)
            return;

        root.history = root.history.map(item => item.source === source ? replacement : item);
        root.toasts = root.toasts.map(item => item.source === source ? replacement : item);

        if (showToast && !root.dnd && !root.open && !source.lastGeneration) {
            root.toasts = root.toasts.filter(item => item.source !== source).concat([replacement]).slice(-4);
        }
    }

    function trimHistory() {
        const dropped = root.history.slice(50);
        root.history = root.history.slice(0, 50);
        for (const item of dropped)
            item.source.dismiss();
    }

    function receive(source) {
        const shouldAlert = !source.lastGeneration && !root.dnd;
        source.tracked = !source.transient || shouldAlert;
        if (!source.tracked)
            return;
        root.history = root.history.filter(item => item.id !== source.id);
        root.toasts = root.toasts.filter(item => item.id !== source.id);

        const model = wrap(source);
        if (!source.transient) {
            root.history = [model].concat(root.history);
            trimHistory();
        }
        if (shouldAlert)
            root.toasts = root.toasts.concat([model]).slice(-4);

        source.closed.connect(function () {
            root.removeSource(source);
        });
        const refresh = function () {
            root.refreshNotification(source, false);
        };
        const refreshAndShow = function () {
            root.refreshNotification(source, true);
        };

        source.actionsChanged.connect(refresh);
        source.appNameChanged.connect(refresh);
        source.appIconChanged.connect(refresh);
        source.imageChanged.connect(refresh);
        source.desktopEntryChanged.connect(refresh);
        source.urgencyChanged.connect(refresh);
        source.expireTimeoutChanged.connect(refresh);
        source.summaryChanged.connect(refreshAndShow);
        source.bodyChanged.connect(refreshAndShow);
    }

    function removeSource(source) {
        root.history = root.history.filter(item => item.source !== source);
        root.toasts = root.toasts.filter(item => item.source !== source);
    }

    function buildGroups(source) {
        const groups = [];
        const byApp = new Map();

        for (const notification of source) {
            let group = byApp.get(notification.appName);
            if (group === undefined) {
                group = {
                    appName: notification.appName,
                    notifications: []
                };
                byApp.set(notification.appName, group);
                groups.push(group);
            }
            group.notifications.push(notification);
        }

        return groups;
    }

    function toggleCenter(anchor) {
        if (root.open && root.anchorItem === anchor) {
            root.open = false;
        } else {
            root.anchorItem = anchor;
            root.open = true;
            root.toasts = [];
        }
    }

    function closeCenter() {
        root.open = false;
    }

    function toggleDnd() {
        root.dnd = !root.dnd;
        if (root.dnd)
            root.toasts = [];
    }

    function removeToast(notification) {
        root.toasts = root.toasts.filter(item => item.source !== notification.source);
    }

    function hide(notification) {
        removeToast(notification);
        if (notification.transient)
            notification.source.expire();
    }

    function dismiss(notification) {
        const source = notification.source;
        removeSource(source);
        source.dismiss();
    }

    function invoke(notification, actionIdentifier) {
        removeToast(notification);
        for (const action of notification.source.actions) {
            if (action.identifier === actionIdentifier) {
                action.invoke();
                return;
            }
        }
        console.warn("Notification action is no longer available:", actionIdentifier);
    }

    function invokeDefault(notification) {
        invoke(notification, "default");
    }

    function clear() {
        const currentToasts = [...root.toasts];
        root.toasts = [];
        for (const notification of currentToasts) {
            if (notification.transient)
                notification.source.expire();
        }

        const currentHistory = [...root.history];
        for (const notification of currentHistory)
            dismiss(notification);
    }
}
