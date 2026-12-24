pragma Singleton

import QtQuick
import Quickshell
import qs
import qs.config
import qs.settings
import qs.wallpaper as Wallpapers

// What you changed here and have not saved. The pages and their banners read it;
// the rest of Pole reads Config, which knows of it only after save().
Singleton {
    id: root

    // a reload keeps them, and so does closing the window
    property var edits: ({})
    property var written: ({}) // profiles, each one whole
    property var picks: ({}) // wallpapers, by screen; "" is every one without its own. A path, or "" to go back to that
    property var from: ({}) // the page each was made on: a setting, "profile night" or "wallpaper"
    onFromChanged: kept.from = JSON.stringify(from)
    onEditsChanged: kept.edits = JSON.stringify(edits)
    onWrittenChanged: kept.written = JSON.stringify(written)
    onPicksChanged: kept.picks = JSON.stringify(picks)
    PersistentProperties {
        id: kept
        property string edits // as text: an object does not survive a reload
        property string written
        property string picks
        property string from
        reloadableId: "draft"
        onReloaded: {
            const [values, profiles, pictures] = [edits, written, picks].map(text => JSON.parse(text || "{}"));
            root.from = JSON.parse(from || "{}");
            root.edits = values;
            root.written = profiles;
            root.picks = pictures;
        }
    }

    // your own choices, and the profiles, as they would be
    readonly property var base: Object.assign({}, Config.base, edits)
    readonly property var profiles: Object.assign({}, Config.profiles, written)
    readonly property string wallpaper: wallpaperOn("")

    function own(screen: string): string {
        return screen === "" ? picks[""] ?? Shared.wallpaper : picks[screen] ?? Wallpapers.Library.screens[screen] ?? "";
    }
    function wallpaperOn(screen: string): string {
        return own(screen) || own("");
    }

    // for a banner: the page's profile over them, or what is in force with your changes on top
    readonly property var view: Profiles.names.includes(Pages.open) ? Object.assign({}, base, profileSet(Pages.open))
        : Object.assign({}, Config.now, edits)

    readonly property var names: Object.keys(edits)
    readonly property int count: names.reduce((sum, name) => sum + weight(name), 0) + Object.keys(written).length + Object.keys(picks).length
    // the pages with something to save; away: one of them is not the page on show
    readonly property var places: [...new Set([...names, ...Object.keys(written).map(p => "profile " + p), ...(Object.keys(picks).length > 0 ? ["wallpaper"] : [])].map(what => from[what] ?? ""))]
    readonly property bool away: places.some(page => page !== Pages.open && !(Pages.under(Pages.open)?.tabs ?? []).includes(page))
    function made(what: string): void {
        from = Object.assign({}, from, { [what]: Pages.open });
    }
    // a choice made of several counts each that is not as it was saved
    function weight(name: string): int {
        const [now, was] = [edits[name], Config.base[name]];
        return !Config.isSet(now) ? 1 : [...new Set([...Object.keys(now), ...Object.keys(was)])].filter(key => plain(now[key]) !== plain(was[key])).length;
    }

    // What was changed last on this page. A banner shows it; changed() says so each
    // time, also when it is the same one again. about: an app's name, where it is one app's.
    property var last: ({ page: "", name: "", about: "" })
    readonly property string touched: last.page === Pages.open ? last.name : ""
    signal touch(string name)

    function show(name: string, about: string): void {
        last = { page: Pages.open, name, about };
        touch(name);
    }

    // the launcher in one piece grows from the island, and not where there is a dock:
    // Launcher.place
    function grows(output: string): bool {
        return view.island && !(view.shelf && view.bottomPills !== "off" && !view.pillsOff.includes(output));
    }

    function changed(name: string): bool {
        return !Config.same(base[name], Config.all[name].is);
    }
    function put(values: var): void {
        const next = Object.assign({}, edits);
        const whole = Object.assign({}, base, values);
        values = Object.assign({}, values);
        if (whole.standbyAfter > Config.latest(whole))
            values.standbyAfter = Config.latest(whole);
        for (const name in values) {
            if (!Config.fits(name, values[name]))
                continue;
            if (!(name in edits))
                made(name);
            if (Config.isSet(values[name]) ? plain(values[name]) === plain(Config.base[name]) : Config.same(values[name], Config.base[name]))
                delete next[name];
            else
                next[name] = values[name];
        }
        edits = next;
    }
    // one part of a choice made of several; undefined takes it out
    function putIn(name: string, key: string, value: var): void {
        const next = Object.assign({}, base[name], { [key]: value });
        if (value === undefined)
            delete next[key];
        put({ [name]: next });
    }
    function reset(names: var): void {
        put(names.reduce((all, name) => Object.assign(all, { [name]: Config.all[name].is }), {}));
    }
    function pickWallpaper(screen: string, path: string): void {
        const next = Object.assign({}, picks, { [screen]: path });
        if (path === (screen === "" ? Shared.wallpaper : Wallpapers.Library.screens[screen] ?? ""))
            delete next[screen];
        made("wallpaper");
        picks = next;
        show("wallpaper", "");
    }

    function profileSet(name: string): var {
        return Config.fitting(profiles[name]?.set);
    }
    // the same whatever the order it was written in, and with nothing in it as without it
    function plain(value: var): string {
        if (!Config.isSet(value))
            return JSON.stringify(value) ?? "";
        const parts = Object.keys(value).sort().map(key => [key, plain(value[key])]).filter(([key, text]) => text !== "" && text !== "{}");
        return `{${parts.map(([key, text]) => `${key}:${text}`).join(",")}}`;
    }
    // change: { when, rank, set }, any of them. A null inside when or set takes that one out
    function setProfile(name: string, change: var): void {
        const next = Object.assign({}, Config.isSet(profiles[name]) ? profiles[name] : {});
        for (const part in change) {
            if (!Config.isSet(change[part])) {
                next[part] = change[part];
                continue;
            }
            const values = Object.assign({}, Config.isSet(next[part]) ? next[part] : {}, change[part]);
            for (const key in values)
                if (values[key] === null)
                    delete values[key];
            next[part] = values;
        }
        const all = Object.assign({}, written, { [name]: next });
        if (plain(next) === plain(Config.profiles[name] ?? {}))
            delete all[name];
        made("profile " + name);
        written = all;
    }

    // settings from somewhere else, in the place of all you have here. Says how it went
    function take(text: string): string {
        let from = null;
        try {
            from = JSON.parse(text);
        } catch (error) {}
        if (!Config.isSet(from) || !Object.keys(from).some(name => name in Config.all || name === "profiles"))
            return "There are no settings of Pole on the clipboard";
        const values = {}, wrong = Object.keys(from).filter(name => !(name in Config.all) && name !== "profiles");
        for (const name in Config.all) {
            const good = Config.fits(name, from[name]);
            values[name] = good ? from[name] : Config.all[name].is;
            if (!good && from[name] !== undefined)
                wrong.push(name);
        }
        edits = {};
        written = {};
        put(values);
        for (const name of Profiles.names) {
            const theirs = Config.isSet(from.profiles) && Config.isSet(from.profiles[name]) ? from.profiles[name] : {};
            if (plain(theirs) !== plain(Config.profiles[name] ?? {}))
                written = Object.assign({}, written, { [name]: theirs });
        }
        return (names.length + Object.keys(written).length === 0 ? "They are the ones you have" : "Look through them, then save")
            + (wrong.length > 0 ? `. Left out, this Pole does not know them: ${wrong.join(", ")}` : "");
    }

    function discard(): void {
        edits = {};
        written = {};
        picks = {};
        from = {};
        last = { page: "", name: "", about: "" };
    }
    // from: the button, which a new theme opens from
    function save(from: Item): void {
        const [values, profiles, pictures] = [edits, written, picks];
        Shared.themeFrom = from;
        for (const name in profiles)
            Profiles.edit(name, profiles[name]);
        Config.put(values);
        discard(); // after it: the button leaves with the change, and the theme asks where it is
        for (const screen in pictures)
            screen === "" ? Shared.setWallpaper(pictures[screen]) : Wallpapers.Library.chooseOn(screen, pictures[screen]);
    }

    // someone else chose the same meanwhile: the file, quick settings, a key
    Connections {
        target: Config
        function onBaseChanged(): void {
            if (root.names.some(name => Config.same(root.edits[name], Config.base[name])))
                root.put(root.edits);
        }
    }
}
