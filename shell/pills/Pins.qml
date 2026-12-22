pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import qs.services
import qs.pills

// What you pinned, in ~/.config/pole/pills.json: the background apps on the
// pill, and the apps of the dock. A background app keeps its place while it is
// closed, until another one needs it.
Singleton {
    id: root

    property var ids: []
    property var dock: null // desktop ids; null until you pin or unpin one
    readonly property var pinned: ids.map(id => Tray.items.find(i => i.id === id)).filter(i => i).slice(0, Spec.most)
    readonly property var others: Tray.items.filter(i => !pinned.includes(i))
    readonly property bool full: pinned.length >= Spec.most

    // false when the pill is full
    function pin(item: SystemTrayItem): bool {
        if (full || pinned.includes(item))
            return !full;
        // the open ones first: they are the ones that must fit
        const open = pinned.map(i => i.id).concat([item.id]);
        save(open.concat(ids.filter(id => !open.includes(id))).slice(0, Spec.most));
        return true;
    }
    // the new app takes the place of the old one
    function swap(item: SystemTrayItem, old: SystemTrayItem): void {
        if (item.id !== old.id)
            save(ids.map(id => id === old.id ? item.id : id === item.id ? old.id : id));
    }
    function unpin(item: SystemTrayItem): void {
        save(ids.filter(id => id !== item.id));
    }
    function save(next: var): void {
        ids = next;
        write();
    }
    function saveDock(next: var): void {
        dock = next;
        write();
    }
    function write(): void {
        file.setText(JSON.stringify(Object.assign({ background: ids }, dock ? { dock } : {}), null, 2) + "\n");
    }

    FileView {
        id: file
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/pole/pills.json"
        blockLoading: true
        printErrors: false
        onLoaded: {
            try {
                const saved = JSON.parse(text());
                root.ids = saved.background ?? [];
                root.dock = saved.dock ?? null;
            } catch (error) {
                console.warn("pills.json cannot be read:", error);
            }
        }
    }
}
