pragma Singleton

import Quickshell
import qs
import qs.config
import qs.services

// From what was typed to what is shown. A result is
// { key, text, group, sub, state, live, icon, app, picture, run, other, dial, hold }:
// app is a theme icon, icon one of livery's glyphs, picture the path of an image,
// other what ctrl ↵ does.
Singleton {
    id: root

    readonly property var prefixes: Options.out.includes("calculator") ? [">", "/", "@"] : ["=", ">", "/", "@"]
    readonly property var images: Shared.wallpapers

    function prefix(query: string): string {
        return prefixes.includes(query[0]) ? query[0] : "";
    }
    // the letters to look for, and to show in bold
    function words(query: string): string {
        return query.slice(prefix(query).length).trim();
    }

    function plain(text: string): string {
        return text.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase();
    }
    // how well a name fits: 0 not at all, 3 when it starts with it
    function fit(text: string, looking: string): int {
        const at = plain(text).indexOf(looking);
        return at < 0 ? 0 : at === 0 ? 3 : /[\s\-_./]/.test(plain(text)[at - 1]) ? 2 : 1;
    }
    // every word typed starts one of its words, in any order: "prev wa"
    function starts(text: string, looking: string): bool {
        const its = plain(text).split(/[\s\-_./]+/);
        return looking.split(/\s+/).every(word => its.some(w => w.startsWith(word)));
    }
    // the best first; what was opened more often wins between equals
    function rank(items: var, looking: string, score: var): var {
        return items.map((item, at) => ({ item, at, score: looking === "" ? 1 : score(item) }))
            .filter(r => r.score > 0)
            .sort((a, b) => b.score - a.score || (Options.byName ? a.item.text.localeCompare(b.item.text) : Memory.count(b.item.key) - Memory.count(a.item.key)) || a.at - b.at)
            .map(r => r.item);
    }

    function ago(at: real): string {
        const minutes = Math.floor((Date.now() - at) / 60000);
        const days = Math.round((new Date().setHours(0, 0, 0, 0) - new Date(at).setHours(0, 0, 0, 0)) / 86400000);
        return minutes < 1 ? "Now" : minutes < 60 ? `${minutes} min ago`
            : days < 1 ? `${Math.floor(minutes / 60)} h ago` : days === 1 ? "Yesterday" : `${days} days ago`;
    }

    function place(window: var): string {
        const space = Niri.workspaces.find(w => w.id === window.workspace_id);
        if (!space)
            return "";
        const away = space.output !== Niri.focusedWorkspace?.output;
        return `Workspace ${space.idx}` + (away ? ` · ${space.output}` : "");
    }
    function column(window: var): string {
        const pos = window.layout?.pos_in_scrolling_layout;
        return pos ? `Column ${pos[0]}` : "Floating";
    }

    function appResult(app: var): var {
        return {
            key: "app:" + app.id, text: app.name, group: "Apps", sub: app.genericName || app.comment, app: app.icon || "?",
            source: app,
            run: () => Apps.launch(app),
            other: () => {
                const open = Apps.windowsOf(app)[0];
                if (open)
                    Niri.focusWindow(open.id);
                return open !== undefined;
            }
        };
    }
    function windowResult(window: var): var {
        const app = Apps.of(window);
        const name = app?.name ?? window.app_id ?? "";
        const title = window.title ?? "";
        return {
            key: "window:" + window.id, text: title === "" || title === name ? name : name === "" ? title : `${name} — ${title}`,
            group: "Windows", sub: place(window) === "" ? column(window) : `${place(window)} · ${column(window).toLowerCase()}`,
            app: app?.icon || "?", window, run: () => Niri.focusWindow(window.id)
        };
    }
    function fileResult(path: string): var {
        return {
            key: "file:" + path, text: Files.nameOf(path), group: "Files", sub: Files.folderOf(path),
            icon: path.endsWith("/") ? "folder" : "file", run: () => Apps.start(["xdg-open", path])
        };
    }
    function wallpaperResult(path: string): var {
        return {
            key: "wallpaper:" + path, text: Files.nameOf(path).replace(/\.[^.]+$/, "").replace(/-/g, " "), group: "Wallpapers", sub: "",
            state: path === Shared.wallpaper ? "Now" : "", picture: path, run: () => Shared.setWallpaper(path)
        };
    }
    function dialResult(dial: var): var {
        return { key: "setting:" + dial.key, text: dial.text, words: dial.words, group: "Settings", icon: dial.icon, sub: "", dial };
    }
    function actionResult(action: var): var {
        return {
            key: "action:" + action.key, text: action.text, words: action.words, group: "Actions", icon: action.icon,
            sub: action.where ?? "", hold: action.hold ?? false, run: action.run
        };
    }

    function windows(looking: string): var {
        return rank(Object.values(Niri.windows).map(windowResult), looking, r => fit(r.text, looking));
    }
    function apps(looking: string): var {
        return rank(Apps.all.filter(a => !Options.hidden.includes(a.id)).map(appResult), looking, r => fit(r.text, looking) * 2
            || (fit(r.source.genericName, looking) > 1 || r.source.keywords.some(k => fit(k, looking) > 1) ? 1 : 0));
    }
    function files(looking: string): var {
        return rank(Files.found.filter(path => !images.includes(path)).map(fileResult), looking, r => fit(r.text, looking));
    }
    // settings come first, so only the start of a word counts
    function settings(looking: string): var {
        return rank(Dials.all.map(dialResult), looking, r => fit(r.text, looking) > 1 ? 2 : fit(r.words, looking) > 1 || starts(`${r.text} ${r.words}`, looking) ? 1 : 0);
    }
    function actions(looking: string): var {
        return rank(Actions.all.map(actionResult), looking, r => fit(r.text, looking) * 2
            || (fit(r.words, looking) > 1 || starts(`${r.text} ${r.words}`, looking) ? 1 : 0));
    }

    // the word itself, or enough of its letters
    function isWallpaper(looking: string): bool {
        return /^wallpapers?(\s|$)/.test(looking) || (looking.length >= Spec.wallpaperLetters && fit("wallpaper", looking) === 3);
    }
    // some by name; after the word "wallpaper", every one, or those the rest names
    function wallpapers(looking: string): var {
        const all = images.map(wallpaperResult), rest = looking.match(/^wallpapers?(?:\s+(.*))?$/);
        if (rest) {
            const name = rest[1] ?? "";
            return name === "" ? all : all.filter(r => fit(r.text, name) > 0 || starts(r.text, name));
        }
        const word = isWallpaper(looking);
        return rank(all, looking, r => fit(r.text, looking) * 2 || (word || starts(r.text, looking) ? 1 : 0)).slice(0, Spec.perGroup);
    }

    // what was opened last, with how it is now
    function recent(): var {
        if (Privacy.hides("recents"))
            return [];
        const pins = Apps.pinned.map(a => "app:" + a.id);
        return Memory.recent.filter(key => !pins.includes(key)).map(key => {
            const app = key.startsWith("app:") ? Apps.find(key.slice(4)) : null;
            if (app && Options.hidden.includes(app.id))
                return null;
            if (!app && !key.startsWith("file:"))
                return null;
            const open = app ? Apps.windowsOf(app)[0] : undefined;
            return Object.assign(app ? appResult(app) : fileResult(key.slice(5)), {
                group: "Recent", live: open !== undefined, state: open ? place(open) || "Running" : ago(Memory.picks[key].at)
            }, open?.title ? { sub: open.title } : {});
        }).filter(r => r).slice(0, Spec.recents);
    }

    function byWorkspace(looking: string): var {
        const space = w => Niri.workspaces.find(s => s.id === w.workspace_id);
        const at = w => w.layout?.pos_in_scrolling_layout ?? [Infinity, 0];
        const here = Niri.focusedWorkspace?.output;
        return windows(looking).sort((a, b) => {
            const s = space(a.window), t = space(b.window);
            return (t?.output === here) - (s?.output === here) || (s?.output ?? "").localeCompare(t?.output ?? "")
                || (s?.idx ?? 0) - (t?.idx ?? 0) || (at(a.window)[0] === at(b.window)[0] ? 0 : at(a.window)[0] - at(b.window)[0])
                || at(a.window)[1] - at(b.window)[1];
        }).map(r => Object.assign(r, { group: place(r.window), sub: column(r.window) }));
    }

    function results(query: string): var {
        const looking = plain(words(query));
        const sign = prefix(query);
        if (sign === "=")
            return [];
        if (sign === ">")
            return actions(looking);
        if (sign === "/")
            return files(looking);
        if (sign === "@")
            return byWorkspace(looking);
        if (looking === "")
            return recent();
        // the wallpaper itself comes before its file, and what turns it before the list
        const pictures = wallpapers(looking), asked = isWallpaper(looking);
        const few = group => group(looking).slice(0, Spec.perGroup);
        // a prefix still finds what is left out here
        const some = (name, group) => Options.out.includes(name) ? [] : few(group);
        // Pole's settings come first by their own name: no app of the kind may hide them
        const own = looking.length > 2 && ["pole settings", "settings"].some(t => t.startsWith(looking))
            ? actions(looking).filter(a => a.key === "action:settings") : [];
        const found = own.concat(some("settings", settings), some("windows", windows), few(apps), asked ? few(actions) : [], pictures, some("files", files), asked ? [] : few(actions).filter(a => !own.some(o => o.key === a.key)));
        if (found.length > 0 || Files.looking && !Options.out.includes("files"))
            return found;
        return [{
            key: "web", text: "Search the web", group: "", sub: "", icon: "web",
            run: () => Apps.start(["xdg-open", Options.web + encodeURIComponent(query.trim())])
        }];
    }
}
