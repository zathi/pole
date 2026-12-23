pragma Singleton

import Quickshell

// Dates as livery writes them: the day, the month in words, 24 hours. The three
// choices are the person's; shell/settings sets them.
Singleton {
    property bool twelve: false // 12 hours, with am and pm
    property int first: 1 // the day a week starts on: 0 is Sunday, 1 Monday
    property bool numbered: false // a month shows the numbers of its weeks

    readonly property var months: ["January", "February", "March", "April", "May", "June", "July",
        "August", "September", "October", "November", "December"]
    readonly property var days: [0, 1, 2, 3, 4, 5, 6].map(i => ["S", "M", "T", "W", "T", "F", "S"][(first + i) % 7])

    // the first day of the week that day is in
    function week(d: var): var {
        return new Date(d.getFullYear(), d.getMonth(), d.getDate() - (d.getDay() - first + 7) % 7);
    }
    // the number of the week that day is in, as ISO 8601 counts: by its Thursday
    function number(d: var): int {
        const thursday = new Date(d.getFullYear(), d.getMonth(), d.getDate() + 4 - (d.getDay() || 7));
        return Math.floor(Math.round((thursday - new Date(thursday.getFullYear(), 0, 1)) / 864e5) / 7) + 1;
    }

    // 14:05, or 2:05
    function digits(d: var, twelve: bool): string {
        return `${twelve ? d.getHours() % 12 || 12 : two(d.getHours())}:${two(d.getMinutes())}`;
    }
    function half(d: var, twelve: bool): string {
        return !twelve ? "" : d.getHours() < 12 ? " am" : " pm";
    }
    function hour(d: var, twelve: bool): string {
        return digits(d, twelve) + half(d, twelve);
    }
    function time(d: var): string {
        return hour(d, twelve);
    }

    function two(n: int): string {
        return String(n).padStart(2, "0");
    }

    function write(d: var, time: bool): string {
        const day = `${d.getDate()} ${months[d.getMonth()].slice(0, 3)} ${d.getFullYear()}`;
        return time ? `${day} · ${two(d.getHours())}:${two(d.getMinutes())}` : day;
    }

    // "18 Dec 2026 · 09:30", with or without the dot, or null
    function read(text: string, time: bool): var {
        const m = text.trim().match(/^(\d{1,2})\s+([a-z]{3,})\s+(\d{4})(?:\s*·?\s*(\d{1,2}):(\d{2}))?$/i);
        if (!m || (time && m[4] === undefined))
            return null;
        const month = months.findIndex(name => name.toLowerCase().startsWith(m[2].toLowerCase()));
        const d = new Date(+m[3], month, +m[1], +(m[4] ?? 0), +(m[5] ?? 0));
        const real = month >= 0 && d.getMonth() === month && d.getDate() === +m[1] && +(m[4] ?? 0) < 24 && +(m[5] ?? 0) < 60;
        return real ? d : null;
    }

    function same(a: var, b: var): bool {
        return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
    }
}
