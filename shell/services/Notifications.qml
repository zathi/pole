pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

// The notification server. Only one program can be it, and it must show what it
// gets, so nothing happens until the part of Pole that shows them calls claim().
// It never takes the place from another program.
Singleton {
    id: root

    readonly property string name: "org.freedesktop.Notifications"
    readonly property int owner: Bus.sessionOwner(name)

    property bool claimed: false
    readonly property bool available: claimed && owner === Quickshell.processId
    readonly property string why: available ? ""
        : !Bus.ready ? "Looking for the notification server"
        : owner ? "Another program shows the notifications"
        : "Nothing shows the notifications yet"

    readonly property list<Notification> here: server.item?.trackedNotifications.values ?? []
    // Those that wait for you. A transient one is only shown, never kept.
    readonly property list<Notification> list: here.filter(n => !n.transient)
    property var times: ({}) // when each one arrived, by id

    signal arrived(Notification notification)

    // the name the settings know its app by
    function app(notification: Notification): string {
        return notification.desktopEntry || notification.appName;
    }
    function clear(): void {
        for (const notification of [...list])
            notification.dismiss();
    }

    // false when another program has the place
    function claim(): bool {
        if (Bus.ready && (owner === 0 || owner === Quickshell.processId))
            claimed = true;
        return claimed;
    }

    // the ones that waited too long go, whoever is there to see it
    readonly property real days: Config.now.notesFor // 0 keeps them
    onDaysChanged: age()
    function age(): void {
        if (days === 0)
            return;
        const now = Date.now(), since = Object.assign({}, times);
        for (const notification of [...list]) {
            since[notification.id] = since[notification.id] ?? new Date(now); // from before a reload
            if (now - since[notification.id] >= days * 86400000)
                notification.expire();
        }
        times = since;
    }
    Timer {
        interval: 600000
        running: root.days > 0
        repeat: true
        onTriggered: root.age()
    }

    LazyLoader {
        id: server
        active: root.claimed

        NotificationServer {
            keepOnReload: true
            persistenceSupported: true
            bodySupported: true
            actionsSupported: true
            imageSupported: true
            inlineReplySupported: true
            onNotification: notification => {
                if (Config.now.mutedApps.includes(root.app(notification)))
                    return;
                root.times = Object.assign({}, root.times, { [notification.id]: new Date() });
                notification.tracked = true;
                root.arrived(notification);
            }
        }
    }
}
