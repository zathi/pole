pragma Singleton

import QtQuick
import Quickshell
import qs.services

// The time and what waits, as the lock and the standby write them.
Singleton {
    readonly property var locale: Qt.locale("en_GB") // interface text is English
    readonly property string time: Qt.formatTime(clock.date, "HH:mm")
    readonly property real hours: clock.hours + clock.minutes / 60
    readonly property int minute: clock.minutes
    readonly property string day: locale.toString(clock.date, "dddd d MMMM").toLowerCase()
    readonly property string shortDay: locale.toString(clock.date, "ddd d MMM").toLowerCase()
    readonly property int waiting: Notifications.list.length

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
