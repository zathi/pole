pragma Singleton

import QtQuick
import Quickshell
import qs.config
import qs.pills
import qs.services
import qs.settings

// Which profile is in force: the one you picked, or else the first, by rank, whose
// time has come. when is { from, to, screen, network, power, full }; any of them is
// enough. Changing a profile never puts it in force by itself.
Singleton {
    id: root

    readonly property var all: [
        { name: "work", icon: "file", text: "For the hours or the desk where you work" },
        { name: "night", icon: "clock", text: "For late hours" },
        { name: "game", icon: "play", text: "For when a game fills the screen" }
    ]
    readonly property list<string> names: all.map(p => p.name)

    // a reload keeps them; the next start of Pole goes back to what the conditions say
    property alias hand: kept.hand
    property alias resting: kept.resting
    PersistentProperties {
        id: kept
        property string hand // picked by hand
        property list<string> resting // stopped by hand: until its conditions end
        reloadableId: "profiles"
    }

    readonly property var held: names.filter(n => reason(n) !== "").sort(before)
    readonly property string active: hand || (held.find(n => !resting.includes(n)) ?? "")

    onHeldChanged: {
        const still = resting.filter(n => held.includes(n));
        if (still.length !== resting.length)
            resting = still;
    }

    function when(name: string): var {
        const said = Config.profiles[name]?.when;
        return Config.isSet(said) ? said : {};
    }
    // 1 wins over 2, and 2 over 3; between equals, what says more, then the order of the list
    function rank(name: string): int {
        const said = Config.profiles[name]?.rank;
        return [1, 2, 3].includes(said) ? said : 2;
    }
    // between equals: a game says more than any window on the full screen, and so does all the rest
    function weight(name: string): int {
        const w = when(name);
        if (w.full === "game" && full === "game")
            return 2;
        return reason(name) === "a window fills the screen" ? 0 : 1;
    }
    function before(a: string, b: string): real {
        return rank(a) - rank(b) || weight(b) - weight(a);
    }
    function use(name: string): void {
        resting = resting.filter(n => n !== name);
        hand = name;
    }
    function stop(): void {
        hand = "";
        resting = [...held];
    }

    // the first whose time has come, but for those that rest
    function first(but: var): string {
        return names.filter(n => reason(n) !== "" && !but.includes(n)).sort(before)[0] ?? "";
    }
    // The profile, all of it, as it is from now on. If it would bring the profile on right now, the
    // profile rests until its conditions end, and comes on the next time they start.
    function edit(name: string, whole: var): void {
        const others = resting.filter(n => n !== name);
        const rested = resting.includes(name), was = reason(name) !== "", led = first(others) === name;
        if (active !== name)
            resting = [...others, name]; // before the change, so that it never flashes on
        Config.keepProfile(name, whole);
        const due = reason(name) !== "";
        if (active !== name && !(due && (rested || !was || !led && first(others) === name)))
            resting = others;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    readonly property int minute: clock.hours * 60 + clock.minutes

    // "9:30" as minutes, or -1
    function minutes(text: var): int {
        const found = String(text ?? "").match(/^(\d{1,2}):(\d{2})$/);
        return found && found[1] < 24 && found[2] < 60 ? found[1] * 60 + Number(found[2]) : -1;
    }
    readonly property string full: {
        const space = Niri.focusedWorkspace;
        const window = Niri.windows[space?.active_window_id ?? -1];
        if (!window || !Fullscreen.on(space.output))
            return "";
        return /^(steam_app_.+|gamescope)$/.test(window.app_id ?? "") || Config.base.games.includes(window.app_id) ? "game" : "app";
    }

    // why its time has come, or ""
    function reason(name: string): string {
        const w = when(name);
        const from = minutes(w.from), to = minutes(w.to);
        if (from >= 0 && to >= 0 && from !== to && (from < to ? minute >= from && minute < to : minute >= from || minute < to))
            return `it is between ${w.from} and ${w.to}`;
        if (w.screen && Quickshell.screens.some(s => s.name === w.screen))
            return `${w.screen} is connected`;
        if (w.network && Network.connected && Network.name === w.network)
            return Privacy.hides("networks") ? "you are on its network" : `you are on ${w.network}`;
        if (w.power === "saver" && Power.profile === "power saver")
            return "power saver is on";
        if (w.power === "battery" && Power.unplugged)
            return "the computer is on battery";
        if (w.full === "game" && full === "game")
            return "a game fills the screen";
        if (w.full === "app" && full !== "")
            return "a window fills the screen";
        return "";
    }
}
