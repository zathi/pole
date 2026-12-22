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
    // A chosen image that is gone stays chosen, and comes back with its file.
    readonly property string current: chosen !== "" && (!looked || images.includes(chosen)) ? chosen : images[0] ?? ""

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
        file.setText(JSON.stringify({ image: path }, null, 2) + "\n");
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
        onLoaded: {
            try {
                root.chosen = JSON.parse(text()).image ?? "";
            } catch (error) {
                console.warn("wallpaper.json cannot be read:", error);
            }
        }
    }
}
