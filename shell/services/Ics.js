.pragma library

// Reads iCalendar text. A repeat rule is DAILY, WEEKLY, MONTHLY or YEARLY with
// INTERVAL, COUNT, UNTIL, BYDAY and EXDATE; anything else shows once.
//
// Rules are worked out in the clock of the event's own zone, so nine o'clock in
// New York stays nine there all year. That clock is a Date read with its UTC
// getters ("wall"); moment() says when it is here.

var weekdays = ["SU", "MO", "TU", "WE", "TH", "FR", "SA"];

// { wall, zone }; zone is "" for a time without one, "Z" for UTC, or its name
function date(text, params) {
    const m = text.match(/^(\d{4})(\d\d)(\d\d)(?:T(\d\d)(\d\d)(\d\d)(Z?))?$/);
    if (!m)
        return null;
    const zone = m[7] || (m[4] ? ((params || "").match(/;TZID="?([^":;]+)/i) || [])[1] || "" : "");
    return { wall: new Date(Date.UTC(+m[1], m[2] - 1, +m[3], +(m[4] || 0), +(m[5] || 0), +(m[6] || 0))), zone };
}

// The zone names a text uses, for the system's zone list. Some programs put
// their own address before the name.
function zonesIn(text) {
    const found = new Set();
    for (const line of text.replace(/\r?\n[ \t]/g, "").split(/\r?\n/)) {
        const m = line.match(/^[A-Z-]+[^:]*;TZID="?([^":;]+)/i);
        if (m && systemName(m[1]))
            found.add(systemName(m[1]));
    }
    return [...found];
}
function systemName(zone) {
    const name = zone.startsWith("/") ? zone.split("/").slice(-2).join("/") : zone;
    return /^[A-Za-z0-9_+-]+(\/[A-Za-z0-9_+-]+)*$/.test(name) ? name : "";
}
// "zone <name>", then a line "<seconds> <+hhmm>" each time its distance changes
function readZones(text) {
    const all = {};
    let now = null;
    for (const line of text.split("\n")) {
        const [first, second] = line.split(" ");
        if (first === "zone")
            now = all[second] = [];
        else if (now && second)
            now.push([Number(first) * 1000, offset(second)]);
    }
    return all;
}
function offset(text) {
    const m = text.match(/^([+-])(\d\d)(\d\d)/);
    return m ? (m[1] === "-" ? -1 : 1) * (m[2] * 60 + +m[3]) * 60000 : 0;
}

// how far a zone is from UTC when its own clock shows wall; null when unknown
function offsetAt(wall, zone, zones) {
    const table = zones.system[systemName(zone)];
    if (table && table.length > 0) {
        const at = t => (table.find(([from], i) => i === table.length - 1 || t < table[i + 1][0]) || table[0])[1];
        const guess = at(wall - table[0][1]);
        return at(wall - guess); // once more, in case the clock changes in between
    }
    // the file's own description: the last change before that time counts
    const changes = zones.own[zone];
    if (!changes || changes.length === 0)
        return null;
    let last = -Infinity, found = changes[0].before;
    for (const c of changes)
        for (const year of c.month ? [wall.getUTCFullYear(), wall.getUTCFullYear() - 1] : [0]) {
            const t = c.month ? Math.max(c.start, nth(year, c.month - 1, c.day, c.start)) : c.start.getTime();
            if (t <= wall && t > last && (!c.until || t <= c.until)) {
                last = t;
                found = c.offset;
            }
        }
    return found;
}
// "2SU" of a month, at the time of day of another date
function nth(year, month, day, like) {
    const [, n, name] = day.match(/^([+-]?\d+)?([A-Z]{2})$/) || [null, 1, "SU"];
    const size = new Date(Date.UTC(year, month + 1, 0)).getUTCDate();
    const all = [];
    for (let k = 1; k <= size; k++)
        if (new Date(Date.UTC(year, month, k)).getUTCDay() === weekdays.indexOf(name))
            all.push(k);
    const k = all[n > 0 ? n - 1 : all.length + Number(n || 1)] || all[all.length - 1];
    return Date.UTC(year, month, k, like.getUTCHours(), like.getUTCMinutes(), like.getUTCSeconds());
}

// when a clock in that zone shows wall. An unknown zone is read as this one, and
// the event says so
function moment(wall, zone, zones) {
    const away = zone === "Z" ? 0 : zone === "" ? null : offsetAt(wall, zone, zones);
    return away !== null ? new Date(wall - away)
        : new Date(wall.getUTCFullYear(), wall.getUTCMonth(), wall.getUTCDate(),
            wall.getUTCHours(), wall.getUTCMinutes(), wall.getUTCSeconds());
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

function parse(text, mine, system) {
    const events = [];
    const zones = { system: system || {}, own: {} };
    let now = null, inside = 0;
    let zone = "", change = null;
    for (const line of text.replace(/\r?\n[ \t]/g, "").split(/\r?\n/)) {
        if (line === "BEGIN:VEVENT") {
            now = { title: "", start: null, end: null, allDay: false, attendees: 0, organizer: "", priority: 0,
                categories: "", skip: [], moved: null, uid: "", off: false };
            inside = 0;
            continue;
        }
        if (!now) {
            const [head, value] = [line.slice(0, line.search(/[:;]/)), line.slice(line.indexOf(":") + 1)];
            if (line === "BEGIN:VTIMEZONE")
                zone = "";
            else if (head === "TZID")
                zones.own[zone = value] = [];
            else if (line === "BEGIN:STANDARD" || line === "BEGIN:DAYLIGHT")
                change = { start: new Date(0), before: 0, offset: 0, month: 0, day: "", until: null };
            else if (change && line.startsWith("END:") && zones.own[zone]) {
                zones.own[zone].push(change);
                change = null;
            } else if (change && head === "DTSTART")
                change.start = (date(value) || { wall: change.start }).wall;
            else if (change && head === "TZOFFSETFROM")
                change.before = offset(value);
            else if (change && head === "TZOFFSETTO")
                change.offset = offset(value);
            else if (change && head === "RRULE") {
                change.month = Number((value.match(/BYMONTH=(\d+)/) || [])[1]) || 0;
                change.day = (value.match(/BYDAY=([^;,]+)/) || [])[1] || "";
                change.until = (date((value.match(/UNTIL=([^;]+)/) || [])[1] || "") || {}).wall || null;
            }
            continue;
        }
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
        case "DTSTART": now.start = date(value, m[2]); now.allDay = !value.includes("T"); break;
        case "DTEND": now.end = date(value, m[2]); break;
        case "DURATION": now.length = minutes(value); break;
        case "RRULE": now.rule = value; break;
        case "EXDATE": now.skip = now.skip.concat(value.split(",").map(v => date(v, m[2])).filter(d => d)); break;
        case "RECURRENCE-ID": now.moved = date(value, m[2]); break;
        case "STATUS": now.off = value === "CANCELLED"; break;
        case "ATTENDEE": now.attendees++; break;
        case "ORGANIZER": now.organizer = address(value); break;
        case "PRIORITY": now.priority = Number(value) || 0; break;
        case "CATEGORIES": now.categories = value.toLowerCase(); break;
        }
    }
    const when = d => moment(d.wall, d.zone, zones).getTime();
    for (const e of events) {
        e.zones = zones;
        e.skip = e.skip.map(when);
        e.unsure = !["", "Z"].includes(e.start.zone) && offsetAt(e.start.wall, e.start.zone, zones) === null;
    }
    for (const e of events) {
        e.kind = e.attendees > 0 && e.organizer !== "" && !mine.map(a => a.toLowerCase()).includes(e.organizer) ? "invite"
            : e.priority >= 1 && e.priority <= 4 ? "important"
            : e.categories.split(",").includes("focus") || /^focus/i.test(e.title) ? "focus" : "";
        const day = e.allDay ? 1440 : 0;
        e.span = e.end ? (e.allDay ? e.end.wall - e.start.wall : when(e.end) - when(e.start)) : (e.length || day) * 60000;
        // one occurrence that moved replaces the one the rule gives
        if (e.moved)
            for (const whole of events)
                if (whole !== e && whole.uid === e.uid && whole.rule)
                    whole.skip.push(when(e.moved));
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
    const when = wall => moment(wall, e.start.zone, e.zones);
    const plain = by.every(d => weekdays.includes(d));
    if (!["DAILY", "WEEKLY", "MONTHLY", "YEARLY"].includes(freq) || Object.keys(rule).some(k => !known.includes(k))
            || (by.length > 0 && !plain && freq !== "MONTHLY"))
        return [when(e.start.wall)];

    const every = Math.max(1, Number(rule.INTERVAL) || 1);
    const until = rule.UNTIL ? date(rule.UNTIL) : null;
    if (until && !rule.UNTIL.includes("T"))
        until.wall.setUTCHours(23, 59, 59);
    const over = wall => until && (until.zone === "Z" ? when(wall) > until.wall : wall > until.wall);
    const count = Number(rule.COUNT) || Infinity;
    const s = e.start.wall;
    const at = (y, m, d) => new Date(Date.UTC(y, m, d, s.getUTCHours(), s.getUTCMinutes(), s.getUTCSeconds()));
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
            const d = at(s.getUTCFullYear(), s.getUTCMonth(), s.getUTCDate() + n);
            some = by.length === 0 || by.includes(weekdays[d.getUTCDay()]) ? [d] : [];
        } else if (freq === "WEEKLY") {
            const first = rule.WKST === "SU" ? 0 : 1;
            const monday = s.getUTCDate() - (s.getUTCDay() - first + 7) % 7 + 7 * n;
            some = by.length === 0 ? [at(s.getUTCFullYear(), s.getUTCMonth(), s.getUTCDate() + 7 * n)]
                : by.map(d => (weekdays.indexOf(d) - first + 7) % 7).sort((a, b) => a - b)
                    .map(d => at(s.getUTCFullYear(), s.getUTCMonth(), monday + d));
        } else if (freq === "MONTHLY") {
            const y = s.getUTCFullYear(), m = s.getUTCMonth() + n;
            const size = new Date(Date.UTC(y, m + 1, 0)).getUTCDate();
            if (by.length === 0)
                some = s.getUTCDate() <= size ? [at(y, m, s.getUTCDate())] : [];
            for (const d of by) {
                const [, nth, name] = d.match(/^([+-]?\d+)?([A-Z]{2})$/) || [];
                const all = [];
                for (let k = 1; k <= size; k++)
                    if (new Date(Date.UTC(y, m, k)).getUTCDay() === weekdays.indexOf(name))
                        all.push(at(y, m, k));
                some = some.concat(nth ? [all[nth > 0 ? nth - 1 : all.length + Number(nth)]].filter(d => d) : all);
            }
            some.sort((a, b) => a - b);
        } else {
            const d = at(s.getUTCFullYear() + n, s.getUTCMonth(), s.getUTCDate());
            some = d.getUTCMonth() === s.getUTCMonth() ? [d] : []; // 29 february
        }
        for (const d of some) {
            if (d < s)
                continue;
            const start = when(d);
            if (++given > count || over(d) || start >= to)
                return found;
            if (!e.skip.includes(start.getTime()))
                found.push(start);
        }
    }
    return found;
}

// what happens between two dates, in order
function between(events, from, to) {
    const all = [];
    for (const e of events)
        for (const start of starts(e, from, to)) {
            // whole days end at midnight, also when a day has 23 or 25 hours
            const end = e.allDay ? new Date(start.getFullYear(), start.getMonth(), start.getDate() + Math.round(e.span / 86400000))
                : new Date(start.getTime() + e.span);
            if (start < to && (end > from || start >= from))
                all.push({ title: e.title, start, end, allDay: e.allDay, unsure: e.unsure, kind: e.kind });
        }
    return all.sort((a, b) => a.start - b.start);
}
