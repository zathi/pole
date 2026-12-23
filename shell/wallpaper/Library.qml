pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import qs.wallpaper

// The images in the folder, and the one you chose, kept in
// ~/.config/pole/wallpaper.json. The folder is only read, and followed: an image
// added to it is there at once.
Singleton {
    id: root

    property list<string> images // full paths, by name
    property bool looked: false // the folder has been read
    property string chosen
    property var screens: ({}) // by name, those with an image of their own
    property real since: 0 // Date.now() when it last changed, or when the time between changes did
    property bool ready: false // the file was read, or there is none: nothing is written before
    property int counted: 0 // the minutes since counts for
    // A chosen image that is gone stays chosen, and comes back with its file.
    readonly property string current: chosen !== "" && (!looked || images.includes(chosen)) ? chosen : images[0] ?? ""

    // the lock's own, kept with the screens' under a name no screen has
    readonly property string lock: ":lock"
    readonly property string locked: looked && !images.includes(screens[lock]) ? "" : screens[lock] ?? ""

    // what a screen shows
    function on(screen: string): string {
        const own = screens[screen] ?? "";
        return own !== "" && (!looked || images.includes(own)) ? own : current;
    }

    // by its path, its file name, or its name without the extension
    function find(name: string): string {
        const file = path => path.slice(path.lastIndexOf("/") + 1);
        return images.find(path => path === name) ?? images.find(path => file(path) === name)
            ?? images.find(path => nameOf(path) === name) ?? "";
    }
    function nameOf(path: string): string {
        return path.slice(path.lastIndexOf("/") + 1).replace(/\.[^.]+$/, "");
    }
    function choose(path: string): void {
        if (!images.includes(path))
            return;
        chosen = path;
        since = Date.now();
        write();
    }
    // "" is the same as the others again
    function chooseOn(screen: string, path: string): void {
        if (path !== "" && !images.includes(path))
            return;
        const next = Object.assign({}, screens, { [screen]: path });
        if (path === "")
            delete next[screen];
        screens = next;
        write();
    }
    function write(): void {
        file.setText(JSON.stringify({ image: chosen, screens, since, counted }, null, 2) + "\n");
    }
    // By itself, once its time has come, also when the computer slept through it. A
    // screen with an image of its own keeps it.
    function tick(): void {
        if (counted !== Options.every) {
            counted = Options.every;
            since = Date.now();
            write();
        } else if (counted > 0 && images.length > 1 && Date.now() - since >= counted * 60000) {
            const others = images.filter(i => i !== current);
            Options.random ? choose(others[Math.floor(Math.random() * others.length)]) : turn(1);
        }
    }
    // 1 is the next one, -1 the previous; after the last comes the first
    function turn(by: int): void {
        const count = images.length;
        if (count > 0)
            choose(images[(images.indexOf(current) + by + count) % count]);
    }

    function read(): void {
        if (folder.status !== FolderListModel.Ready)
            return;
        const found = [];
        for (let i = 0; i < folder.count; i++)
            found.push(folder.get(i, "filePath"));
        images = found;
        looked = true;
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
        enabled: root.ready && Options.every > 0
        onEnabledChanged: if (enabled) root.tick()
        onDateChanged: if (enabled) root.tick()
    }

    FolderListModel {
        id: folder
        folder: "file://" + encodeURI(Options.folder)
        nameFilters: ["*.png", "*.jpg", "*.jpeg"]
        caseSensitive: false
        showDirs: false
        sortCaseSensitive: false
        onStatusChanged: root.read()
        onCountChanged: root.read()
        onDataChanged: root.read()
        onModelReset: root.read()
    }

    FileView {
        id: file
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/pole/wallpaper.json"
        blockLoading: true
        printErrors: false
        onLoadFailed: root.ready = true
        onLoaded: {
            try {
                const kept = JSON.parse(text());
                root.chosen = kept.image ?? "";
                root.screens = kept.screens ?? {};
                root.since = kept.since ?? 0;
                root.counted = kept.counted ?? 0;
            } catch (error) {
                console.warn("wallpaper.json cannot be read:", error);
            }
            root.ready = true;
        }
    }
}
