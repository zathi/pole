pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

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
        : !Bus.ready ? "looking for the notification server"
        : owner ? "another program shows the notifications"
        : "nothing shows the notifications yet"

    readonly property list<Notification> list: server.item?.trackedNotifications.values ?? []
    property var times: ({}) // when each one arrived, by id

    signal arrived(Notification notification)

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
                root.times = Object.assign({}, root.times, { [notification.id]: new Date() });
                notification.tracked = true;
                root.arrived(notification);
            }
        }
    }
}
