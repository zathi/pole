pragma Singleton

import Quickshell

// Dates as livery writes them: the day, the month in words, 24 hours.
Singleton {
    readonly property var months: ["January", "February", "March", "April", "May", "June", "July",
        "August", "September", "October", "November", "December"]
    readonly property var days: ["M", "T", "W", "T", "F", "S", "S"] // weeks start on Monday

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
