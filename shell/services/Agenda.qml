pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "Ics.js" as Ics

// Your calendars, from .ics files and vdir folders on this computer.
Singleton {
    id: root

    // What Settings will change (Phase 8)
    property list<string> calendars: [`${Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share"}/pole/calendars`]
    property list<string> addresses: [] // yours: an invite comes from someone else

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
        return [d.getHours(), d.getMinutes()].map(n => String(n).padStart(2, "0")).join(":");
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
                root.text = text;
                const names = Ics.zonesIn(text);
                if (names.length === 0)
                    root.events = Ics.parse(text, root.addresses, {});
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
            onStreamFinished: root.events = Ics.parse(root.text, root.addresses, Ics.readZones(text))
        }
    }
}
