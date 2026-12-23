pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import "Ics.js" as Ics

// Your calendars, from .ics files and vdir folders on this computer.
Singleton {
    id: root

    readonly property list<string> calendars: Config.now.calendars
    readonly property list<string> addresses: Config.now.addresses // yours: an invite comes from someone else
    onCalendarsChanged: Qt.callLater(read) // once the command has the new ones
    onAddressesChanged: Qt.callLater(read)

    property var events: [] // as the files have them
    property bool ready: false // read once
    onEventsChanged: ready = true
    property string text // the files, as last read
    property string made // what else the events were made from, see basis()
    readonly property bool available: events.length > 0
    readonly property string why: available ? "" : "No calendar"

    readonly property var weekdays: ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
    readonly property date now: clock.date
    readonly property date today: new Date(now.getFullYear(), now.getMonth(), now.getDate())
    readonly property real hours: now.getHours() + now.getMinutes() / 60
    readonly property var week: between(today, day(7))

    // the next thing with a time, or the one that is on
    readonly property var next: week.find(e => !e.allDay && !e.unsure && e.start > now) ?? null

    // What happens from one moment to another, in order: { title, start, end, allDay,
    // unsure, kind }. In a binding it follows the files.
    function between(from: date, to: date): var {
        return Ics.between(events, from, to);
    }
    // midnight, some days from today
    function day(n: int): date {
        return new Date(today.getFullYear(), today.getMonth(), today.getDate() + n);
    }
    // what touches that day
    function on(n: int): var {
        return between(day(n), day(n + 1));
    }
    function time(d: date): string {
        const h = d.getHours(), m = String(d.getMinutes()).padStart(2, "0");
        return Config.now.clock === "12" ? `${h % 12 || 12}:${m} ${h < 12 ? "am" : "pm"}` : `${String(h).padStart(2, "0")}:${m}`;
    }
    function until(d: date): string {
        const minutes = Math.max(1, Math.ceil((d - now) / 60000));
        const h = Math.floor(minutes / 60), m = minutes % 60;
        return h >= 24 ? weekdays[d.getDay()] : "In " + [h ? `${h} h` : "", m ? `${m} min` : ""].filter(t => t).join(" ");
    }
    // Besides the files, the events depend on whose invites they are, on the computer's
    // time zone, and on the day: the zones are looked up around it.
    function basis(): string {
        const day = new Date();
        return [day.toDateString(), day.getTimezoneOffset(), ...addresses].join("\n");
    }
    function make(zones: var): void {
        made = basis();
        events = Ics.parse(text, addresses, zones);
    }
    function read(): void {
        files.running = true;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    Timer {
        interval: 300000 // the files are read again
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.read()
    }
    Process {
        id: files
        // a file, a folder of files, or a folder of calendars
        command: ["sh", "-c", 'for p; do for f in "$p" "$p"/*.ics "$p"/*/*.ics; do [ -f "$f" ] && cat "$f" && echo; done; done; true',
            "sh", ...root.calendars]
        stdout: StdioCollector {
            onStreamFinished: {
                // thousands of events hold the screen for a quarter of a second
                if (text === root.text && root.made === root.basis())
                    return;
                root.made = "";
                root.text = text;
                const names = Ics.zonesIn(text);
                if (names.length === 0)
                    root.make({});
                else
                    zones.exec(["sh", "-c", zones.script, "sh", ...names]);
            }
        }
    }
    // Qt's engine knows no time zone but this one: ask the system for each zone's
    // distance from UTC and when it changes, from a year ago to four years ahead.
    Process {
        id: zones

        readonly property string script: `from=$(($(date +%s) / 3600 * 3600 - 31536000))
            for z; do
                [ -f "\${TZDIR:-/etc/zoneinfo}/$z" ] || [ -f "/usr/share/zoneinfo/$z" ] || continue
                echo "zone $z"
                seq -f @%.0f $from 3600 $((from + 157680000)) | TZ="$z" date -f - "+%s %z" | uniq -f 1
            done`

        stdout: StdioCollector {
            onStreamFinished: root.make(Ics.readZones(text))
        }
    }
}
