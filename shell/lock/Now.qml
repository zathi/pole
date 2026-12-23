pragma Singleton

import QtQuick
import Quickshell
import qs.config
import qs.kit
import qs.services
import qs.lock

// The time and what waits, as the lock and the standby write them.
Singleton {
    readonly property var locale: Qt.locale("en_GB") // interface text is English
    readonly property string time: Dates.time(clock.date)
    readonly property real hours: clock.hours + clock.minutes / 60
    readonly property int minute: clock.minutes
    readonly property string day: locale.toString(clock.date, "dddd d MMMM")
    readonly property string shortDay: locale.toString(clock.date, "ddd d MMM")
    // Counted before a Pole that was killed while locked: the notifications went with
    // it, the number did not. Lock.qml sets it.
    property int kept: 0
    readonly property int waiting: kept + Notifications.list.length

    // the newest of those that wait, in one line, or "" when that stays private
    readonly property string last: {
        if (!Options.says || Privacy.hides("notifications") || Notifications.list.length === 0)
            return "";
        const at = n => Notifications.times[n.id]?.getTime() ?? 0;
        const note = [...Notifications.list].sort((a, b) => at(b) - at(a) || b.id - a.id)[0];
        const body = note.body.replace(/<[^>]*>/g, "").replace(/\s+/g, " ").trim();
        return [note.appName, note.summary, body].filter(t => t !== "").join(" · ");
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
