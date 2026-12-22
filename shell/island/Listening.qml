pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.island

// How much you listened, this week and the last. It stays on this computer.
Singleton {
    id: root

    property bool on: false
    property bool loaded: false
    // { monday, days: [7 of seconds], artists: { name: { seconds, tracks: { title: { seconds, cover } } } }, before }
    property var week: fresh(0)
    readonly property real total: week.days.reduce((a, b) => a + b, 0)
    readonly property bool any: total > 0 || week.before > 0
    readonly property var top: Object.entries(week.artists).sort((a, b) => b[1].seconds - a[1].seconds).slice(0, 4)
        .map(([name, a]) => {
            const most = Object.values(a.tracks).sort((x, y) => y.seconds - x.seconds)[0];
            return { name, seconds: a.seconds, cover: most?.cover ?? "" };
        })

    // weeks start on Monday
    function monday(d: date): string {
        const m = new Date(d.getFullYear(), d.getMonth(), d.getDate() - (d.getDay() + 6) % 7);
        return Qt.formatDate(m, "yyyy-MM-dd");
    }
    function fresh(before: real): var {
        return { monday: monday(new Date()), days: [0, 0, 0, 0, 0, 0, 0], artists: {}, before };
    }
    // a new week: this one becomes the last one, if it was the one just before
    function turn(): void {
        const now = new Date();
        if (week.monday === monday(now))
            return;
        const last = monday(new Date(now.getFullYear(), now.getMonth(), now.getDate() - 7));
        week = fresh(week.monday === last ? total : 0);
    }
    function write(seconds: real): string {
        const minutes = Math.round(seconds / 60), h = Math.floor(minutes / 60);
        return [h ? `${h} h` : "", minutes % 60 || !h ? `${minutes % 60} min` : ""].filter(t => t).join(" ");
    }

    function add(seconds: real): void {
        turn();
        const next = Object.assign({}, week, { days: [...week.days] });
        next.days[(new Date().getDay() + 6) % 7] += seconds;
        const artist = Players.artist, title = Players.title;
        if (artist !== "") {
            const old = week.artists[artist] ?? { seconds: 0, tracks: {} };
            const track = old.tracks[title] ?? { seconds: 0, cover: "" };
            next.artists = Object.assign({}, week.artists, { [artist]: { seconds: old.seconds + seconds,
                tracks: Object.assign({}, old.tracks, { [title]:
                    { seconds: track.seconds + seconds, cover: Players.cover || track.cover } }) } });
        }
        week = next;
        file.setText(JSON.stringify(week));
    }

    Timer {
        interval: Spec.count
        running: root.on && root.loaded && Players.playing && !Audio.muted && Players.current?.volume !== 0
        repeat: true
        onTriggered: root.add(interval / 1000)
    }
    FileView {
        id: file
        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/pole/music-week.json`
        atomicWrites: true
        printErrors: false
        onLoaded: {
            try {
                const kept = JSON.parse(text());
                if (kept.days?.length === 7 && kept.artists)
                    root.week = kept;
            } catch (error) {
                console.warn("music week:", error);
            }
            root.turn();
            root.loaded = true;
        }
        onLoadFailed: root.loaded = true
    }
}
