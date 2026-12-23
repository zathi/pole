pragma Singleton

import QtQuick
import Quickshell
import qs
import qs.config
import qs.settings

// What you changed here and have not saved. The pages and their banners read it;
// the rest of Pole reads Config, which knows of it only after save().
Singleton {
    id: root

    // a reload keeps them, and so does closing the window
    property alias edits: kept.edits
    property alias written: kept.written // profiles, each one whole
    property alias picked: kept.picked // a wallpaper, or ""
    PersistentProperties {
        id: kept
        property var edits: ({})
        property var written: ({})
        property string picked
        reloadableId: "draft"
    }

    // your own choices, and the profiles, as they would be
    readonly property var base: Object.assign({}, Config.base, edits)
    readonly property var profiles: Object.assign({}, Config.profiles, written)
    readonly property string wallpaper: picked || Shared.wallpaper

    // for a banner: the page's profile over them, or what is in force with your changes on top
    readonly property var view: Profiles.names.includes(Pages.open) ? Object.assign({}, base, profileSet(Pages.open))
        : Object.assign({}, Config.now, edits)

    readonly property var names: Object.keys(edits)
    readonly property int count: names.length + Object.keys(written).length + (picked !== "" ? 1 : 0)

    // What was changed last on this page. A banner shows it; changed() says so each
    // time, also when it is the same one again. about: an app's name, where it is one app's.
    property var last: ({ page: "", name: "", about: "" })
    readonly property string touched: last.page === Pages.open ? last.name : ""
    signal touch(string name)

    function show(name: string, about: string): void {
        last = { page: Pages.open, name, about };
        touch(name);
    }

    function changed(name: string): bool {
        return !Config.same(base[name], Config.all[name].is);
    }
    function put(values: var): void {
        const next = Object.assign({}, edits);
        for (const name in values) {
            if (!Config.fits(name, values[name]))
                continue;
            if (Config.same(values[name], Config.base[name]))
                delete next[name];
            else
                next[name] = values[name];
        }
        edits = next;
    }
    function reset(names: var): void {
        put(names.reduce((all, name) => Object.assign(all, { [name]: Config.all[name].is }), {}));
    }
    function pickWallpaper(path: string): void {
        picked = path === Shared.wallpaper ? "" : path;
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
        written = all;
    }

    function discard(): void {
        edits = {};
        written = {};
        picked = "";
        last = { page: "", name: "", about: "" };
    }
    function save(): void {
        const [values, profiles, picture] = [edits, written, picked];
        discard();
        for (const name in profiles)
            Profiles.edit(name, profiles[name]);
        Config.put(values);
        if (picture !== "")
            Shared.setWallpaper(picture);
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
