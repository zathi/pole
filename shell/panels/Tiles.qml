pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Which quick settings you keep, in what order and how wide, in
// ~/.config/pole/panels.json.
Singleton {
    id: root

    readonly property var known: ["network", "bluetooth", "microphone", "record", "screenshot", "light theme", "colour picker"]
    readonly property var first: [ // board 24, without what is not built yet
        { id: "network", wide: true },
        { id: "bluetooth", wide: false },
        { id: "microphone", wide: false },
        { id: "record", wide: false },
        { id: "screenshot", wide: false }
    ]

    property var list: first
    readonly property var ids: list.map(t => t.id)
    readonly property var spare: known.filter(id => !ids.includes(id))

    function wide(id: string): bool {
        return list.find(t => t.id === id)?.wide ?? false;
    }
    // while it is dragged nothing is written
    function move(id: string, to: int): void {
        const tile = list.find(t => t.id === id);
        if (!tile || to < 0 || to >= list.length)
            return;
        const next = list.filter(t => t !== tile);
        next.splice(to, 0, tile);
        list = next;
    }
    function widen(id: string): void {
        list = list.map(t => t.id === id ? { id, wide: !t.wide } : t);
        save();
    }
    function remove(id: string): void {
        list = list.filter(t => t.id !== id);
        save();
    }
    function add(id: string): void {
        list = [...list, { id, wide: false }];
        save();
    }
    function reset(): void {
        list = first;
        save();
    }
    function save(): void {
        file.setText(JSON.stringify({ tiles: list }, null, 2) + "\n");
    }

    FileView {
        id: file
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/pole/panels.json"
        blockLoading: true
        atomicWrites: true
        printErrors: false
        onLoaded: {
            try {
                const saved = JSON.parse(text()).tiles;
                if (Array.isArray(saved))
                    root.list = saved.filter((t, i) => root.known.includes(t?.id) && saved.findIndex(o => o?.id === t.id) === i)
                        .map(t => ({ id: t.id, wide: t.wide === true }));
            } catch (error) {
                console.warn("panels.json cannot be read:", error);
            }
        }
    }
}
