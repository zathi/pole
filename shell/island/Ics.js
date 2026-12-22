.pragma library

// Reads iCalendar text. A repeat rule is DAILY, WEEKLY, MONTHLY or YEARLY with
// INTERVAL, COUNT, UNTIL, BYDAY and EXDATE; anything else shows once. A time
// with a time zone name is read as local time: Qt's engine has no zone list.

var weekdays = ["SU", "MO", "TU", "WE", "TH", "FR", "SA"];

function date(text) {
    const m = text.match(/^(\d{4})(\d\d)(\d\d)(?:T(\d\d)(\d\d)(\d\d)(Z?))?$/);
    if (!m)
        return null;
    return m[7] ? new Date(Date.UTC(+m[1], m[2] - 1, +m[3], +m[4], +m[5], +m[6]))
        : new Date(+m[1], m[2] - 1, +m[3], +(m[4] || 0), +(m[5] || 0), +(m[6] || 0));
}

function words(text) {
    return text.replace(/\\n/gi, " ").replace(/\\([,;\\])/g, "$1").trim();
}

function minutes(text) {
    const m = text.match(/^P(?:(\d+)W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:\d+S)?)?$/);
    return m ? (+(m[1] || 0) * 7 + +(m[2] || 0)) * 1440 + +(m[3] || 0) * 60 + +(m[4] || 0) : 0;
}

function address(text) {
    return text.replace(/^mailto:/i, "").toLowerCase();
}

function parse(text, mine) {
    const events = [];
    let now = null, inside = 0;
    for (const line of text.replace(/\r?\n[ \t]/g, "").split(/\r?\n/)) {
        if (line === "BEGIN:VEVENT") {
            now = { title: "", start: null, end: null, allDay: false, attendees: 0, organizer: "", priority: 0,
                categories: "", skip: [], moved: null, uid: "", off: false };
            inside = 0;
            continue;
        }
        if (!now)
            continue;
        if (line === "END:VEVENT") {
            if (now.start && !now.off)
                events.push(now);
            now = null;
            continue;
        }
        if (line.startsWith("BEGIN:"))
            inside++; // an alarm has its own lines
        if (line.startsWith("END:"))
            inside--;
        const m = line.match(/^([A-Z-]+)((?:;(?:"[^"]*"|[^":])*)?):(.*)$/i);
        if (!m || inside > 0)
            continue;
        const value = m[3];
        switch (m[1].toUpperCase()) {
        case "SUMMARY": now.title = words(value); break;
        case "UID": now.uid = value; break;
        case "DTSTART": now.start = date(value); now.allDay = !value.includes("T"); break;
        case "DTEND": now.end = date(value); break;
        case "DURATION": now.length = minutes(value); break;
        case "RRULE": now.rule = value; break;
        case "EXDATE": now.skip = now.skip.concat(value.split(",").map(v => date(v)).filter(d => d).map(d => d.getTime())); break;
        case "RECURRENCE-ID": now.moved = date(value); break;
        case "STATUS": now.off = value === "CANCELLED"; break;
        case "ATTENDEE": now.attendees++; break;
        case "ORGANIZER": now.organizer = address(value); break;
        case "PRIORITY": now.priority = Number(value) || 0; break;
        case "CATEGORIES": now.categories = value.toLowerCase(); break;
        }
    }
    for (const e of events) {
        e.kind = e.attendees > 0 && e.organizer !== "" && !mine.map(a => a.toLowerCase()).includes(e.organizer) ? "invite"
            : e.priority >= 1 && e.priority <= 4 ? "important"
            : e.categories.split(",").includes("focus") || /^focus/i.test(e.title) ? "focus" : "";
        const day = e.allDay ? 1440 : 0;
        e.span = e.end ? e.end - e.start : (e.length || day) * 60000;
        // one occurrence that moved replaces the one the rule gives
        if (e.moved)
            for (const whole of events)
                if (whole !== e && whole.uid === e.uid && whole.rule)
                    whole.skip.push(e.moved.getTime());
    }
    return events;
}

// every start of one event before `to`, oldest first
function starts(e, from, to) {
    const rule = {};
    for (const part of (e.rule || "").split(";")) {
        const [key, value] = part.split("=");
        if (key)
            rule[key.toUpperCase()] = value;
    }
    const known = ["FREQ", "INTERVAL", "COUNT", "UNTIL", "BYDAY", "WKST"];
    const by = (rule.BYDAY || "").split(",").filter(d => d);
    const freq = rule.FREQ;
    const plain = by.every(d => weekdays.includes(d));
    if (!["DAILY", "WEEKLY", "MONTHLY", "YEARLY"].includes(freq) || Object.keys(rule).some(k => !known.includes(k))
            || (by.length > 0 && !plain && freq !== "MONTHLY"))
        return [e.start];

    const every = Math.max(1, Number(rule.INTERVAL) || 1);
    const last = rule.UNTIL ? date(rule.UNTIL) : null;
    if (last && !rule.UNTIL.includes("T"))
        last.setHours(23, 59, 59);
    const count = Number(rule.COUNT) || Infinity;
    const s = e.start;
    const at = (y, m, d) => new Date(y, m, d, s.getHours(), s.getMinutes(), s.getSeconds());
    const found = [];
    let given = 0;

    // skip what is far in the past, unless the rule counts
    let i = 0;
    if (count === Infinity) {
        const days = { DAILY: 1, WEEKLY: 7, MONTHLY: 31, YEARLY: 366 }[freq] * every;
        i = Math.max(0, Math.floor((from - s - e.span) / 86400000 / days) - 1);
    }
    for (let guard = 0; guard < 5000; guard++, i++) {
        const n = i * every;
        let some = [];
        if (freq === "DAILY") {
            const d = at(s.getFullYear(), s.getMonth(), s.getDate() + n);
            some = by.length === 0 || by.includes(weekdays[d.getDay()]) ? [d] : [];
        } else if (freq === "WEEKLY") {
            const first = rule.WKST === "SU" ? 0 : 1;
            const monday = s.getDate() - (s.getDay() - first + 7) % 7 + 7 * n;
            some = by.length === 0 ? [at(s.getFullYear(), s.getMonth(), s.getDate() + 7 * n)]
                : by.map(d => (weekdays.indexOf(d) - first + 7) % 7).sort((a, b) => a - b)
                    .map(d => at(s.getFullYear(), s.getMonth(), monday + d));
        } else if (freq === "MONTHLY") {
            const y = s.getFullYear(), m = s.getMonth() + n;
            const size = new Date(y, m + 1, 0).getDate();
            if (by.length === 0)
                some = s.getDate() <= size ? [at(y, m, s.getDate())] : [];
            for (const d of by) {
                const [, nth, name] = d.match(/^([+-]?\d+)?([A-Z]{2})$/) || [];
                const all = [];
                for (let k = 1; k <= size; k++)
                    if (new Date(y, m, k).getDay() === weekdays.indexOf(name))
                        all.push(at(y, m, k));
                some = some.concat(nth ? [all[nth > 0 ? nth - 1 : all.length + Number(nth)]].filter(d => d) : all);
            }
            some.sort((a, b) => a - b);
        } else {
            const d = at(s.getFullYear() + n, s.getMonth(), s.getDate());
            some = d.getMonth() === s.getMonth() ? [d] : []; // 29 february
        }
        for (const d of some) {
            if (d < s)
                continue;
            if (++given > count || (last && d > last) || d >= to)
                return found;
            if (!e.skip.includes(d.getTime()))
                found.push(d);
        }
    }
    return found;
}

// what happens between two dates, in order
function between(events, from, to) {
    const all = [];
    for (const e of events)
        for (const start of starts(e, from, to)) {
            const end = new Date(start.getTime() + e.span);
            if (start < to && (end > from || start >= from))
                all.push({ title: e.title, start, end, allDay: e.allDay, kind: e.kind });
        }
    return all.sort((a, b) => a.start - b.start);
}
