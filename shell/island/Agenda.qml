pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "Ics.js" as Ics
import qs.kit
import qs.island

// The next days, from .ics files and vdir folders on this computer.
Singleton {
    id: root

    property var events: [] // as the files have them
    property bool ready: false // read once
    onEventsChanged: ready = true
    property string text // the files, while their time zones are looked up
    readonly property bool available: events.length > 0
    readonly property string why: available ? "" : "no calendar"

    readonly property var weekdays: ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
    readonly property date now: clock.date
    readonly property date today: new Date(now.getFullYear(), now.getMonth(), now.getDate())
    readonly property real hours: now.getHours() + now.getMinutes() / 60
    readonly property var week: Ics.between(events, today, day(Spec.days))

    // the next thing with a time, or the one that is on
    readonly property var next: week.find(e => !e.allDay && !e.unsure && e.start > now) ?? null

    // midnight, some days from today
    function day(n: int): date {
        return new Date(today.getFullYear(), today.getMonth(), today.getDate() + n);
    }
    // what touches that day
    function on(n: int): var {
        const from = day(n), to = day(n + 1);
        return week.filter(e => e.start < to && (e.end > from || e.start >= from));
    }
    function time(d: date): string {
        return Dates.two(d.getHours()) + ":" + Dates.two(d.getMinutes());
    }
    function until(d: date): string {
        const minutes = Math.max(1, Math.ceil((d - now) / 60000));
        const h = Math.floor(minutes / 60), m = minutes % 60;
        return h >= 24 ? weekdays[d.getDay()] : "in " + [h ? `${h} h` : "", m ? `${m} min` : ""].filter(t => t).join(" ");
    }
    function read(): void {
        files.running = true;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    Timer {
        interval: Spec.reread
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.read()
    }
    Process {
        id: files
        // a file, a folder of files, or a folder of calendars
        command: ["sh", "-c", 'for p; do for f in "$p" "$p"/*.ics "$p"/*/*.ics; do [ -f "$f" ] && cat "$f" && echo; done; done; true',
            "sh", ...Options.calendars]
        stdout: StdioCollector {
            onStreamFinished: {
                root.text = text;
                const names = Ics.zonesIn(text);
                if (names.length === 0)
                    root.events = Ics.parse(text, Options.addresses, {});
                else
                    zones.exec(["sh", "-c", zones.script, "sh", ...names]);
            }
        }
    }
    // Qt's engine knows no time zone but this one: ask the system for each zone's
    // distance from UTC, hour by hour, around the days that show.
    Process {
        id: zones

        readonly property string script: `from=$(($(date +%s) / 3600 * 3600 - 172800))
            for z; do
                [ -f "\${TZDIR:-/etc/zoneinfo}/$z" ] || [ -f "/usr/share/zoneinfo/$z" ] || continue
                echo "zone $z"
                seq -f @%.0f $from 3600 $((from + ${(Spec.days + 4) * 86400})) | TZ="$z" date -f - "+%s %z"
            done`

        stdout: StdioCollector {
            onStreamFinished: root.events = Ics.parse(root.text, Options.addresses, Ics.readZones(text))
        }
    }
}
