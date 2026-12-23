pragma Singleton

import QtQuick
import Quickshell
import qs.config

// The weather of the city you chose, from Open-Meteo (https://open-meteo.com, CC BY 4.0,
// no key). Nothing is asked while it is off or without a city, and only the city's
// coordinates are sent. The cities are in cities.tsv, see tools/gen-cities.
Singleton {
    id: root

    readonly property var city: Config.now.weatherCity // name and where, latitude, longitude
    readonly property bool on: Config.now.weather && placed(city)
    readonly property string at: on ? `latitude=${Number(city[1])}&longitude=${Number(city[2])}` : ""
    property bool asking: false
    property string why // it could not be read, or ""

    property bool known: false // there is something below, and it is not old
    property real celsius: 0
    property var hours: [] // { from, wet }: an hour each, in order, from the one that is on
    // the next time it rains, or the time it began, in ms; 0 is not in the hours known
    readonly property real rain: (hours.find(h => h.wet) ?? { from: 0 }).from
    readonly property bool raining: hours[0]?.wet ?? false

    signal rainComing(string text)

    readonly property int every: 1800000
    readonly property int again: 300000 // after it failed
    readonly property int patience: 20000 // for an answer
    readonly property int old: 7200000 // after this, what was read says nothing about now
    readonly property int likely: 60 // percent, from where it counts as rain
    readonly property int soon: 3600000

    function placed(city: var): bool {
        return city.length === 3 && Math.abs(Number(city[1])) <= 90 && Math.abs(Number(city[2])) <= 180;
    }
    function degrees(celsius: real, unit: string): string {
        const n = Math.round(unit === "fahrenheit" ? celsius * 9 / 5 + 32 : celsius);
        return `${n === 0 ? 0 : n}°`.replace("-", "−");
    }

    onAtChanged: {
        known = false;
        hours = [];
        why = "";
        kept.told = 0;
        ask();
    }
    Component.onCompleted: ask()

    property var request: null
    property real read: 0
    function ask(): void {
        request?.abort();
        request = null;
        asking = at !== "";
        if (!asking)
            return;
        const mine = new XMLHttpRequest();
        request = mine;
        limit.restart();
        mine.onreadystatechange = () => {
            if (mine !== root.request || mine.readyState !== XMLHttpRequest.DONE)
                return;
            root.request = null;
            root.asking = false;
            limit.stop();
            root.take(mine.status, mine.responseText);
        };
        mine.open("GET", `https://api.open-meteo.com/v1/forecast?${at}&current=temperature_2m&hourly=precipitation_probability&forecast_hours=13&timeformat=unixtime`);
        mine.send();
    }
    function take(status: int, text: string): void {
        try {
            if (status !== 200)
                throw new Error(status === 0 ? "no answer" : `it answered ${status}`);
            const { current, hourly } = JSON.parse(text);
            if (typeof current.temperature_2m !== "number")
                throw new Error("no temperature");
            celsius = current.temperature_2m;
            // a chance is of the hour before its time
            const all = hourly.time.map((t, i) => ({ from: t * 1000 - 3600000, wet: hourly.precipitation_probability[i] >= likely }));
            hours = all.filter(h => h.from + 3600000 > Date.now());
            read = Date.now();
            known = true;
            why = "";
            tell();
        } catch (error) {
            console.warn("weather:", error.message);
            why = "Open-Meteo did not answer";
            known = known && Date.now() - read < old;
        }
        next.interval = why === "" ? every : again;
        next.restart();
    }
    // Once for each rain: the one that was told lasts until its last wet hour.
    function tell(): void {
        const now = Date.now();
        if (!Config.now.rainWarning || !known || rain === 0 || raining || rain - now > soon)
            return;
        const first = hours.findIndex(h => h.wet);
        const dry = hours.slice(first).find(h => !h.wet)?.from ?? hours[hours.length - 1].from + 3600000;
        if (rain >= kept.told)
            rainComing(`Rain at ${Agenda.time(new Date(rain))}`);
        kept.told = Math.max(kept.told, dry);
    }

    Timer {
        id: next
        running: root.on && !root.asking
        onTriggered: root.ask()
    }
    Timer {
        id: limit
        interval: root.patience
        onTriggered: {
            const late = root.request;
            root.request = null;
            root.asking = false;
            late?.abort();
            root.take(0, "");
        }
    }
    // the hours go by between two readings
    SystemClock {
        precision: SystemClock.Minutes
        enabled: root.on
        onDateChanged: {
            root.hours = root.hours.filter(h => h.from + 3600000 > Date.now());
            root.known = root.known && Date.now() - root.read < root.old;
            root.tell();
        }
    }
    PersistentProperties {
        id: kept
        property real told: 0 // the end of the rain that was told
        reloadableId: "weather"
    }
}
