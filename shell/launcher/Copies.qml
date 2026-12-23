pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services

// What was copied, the latest first: { id, kind, text, width, height, at, pinned }.
// It is kept where a logout clears it; only the pinned are written to disk, or all of
// it where you ask that it lasts, and just this person can read them there. Passwords
// from a manager are never kept.
Singleton {
    id: root

    property bool available: false
    readonly property string why: available ? "" : "The clipboard history needs wl-clipboard"
    property var all: []
    readonly property int loose: all.filter(c => !c.pinned).length

    readonly property string brief: Quickshell.env("XDG_RUNTIME_DIR") + "/pole/clipboard"
    readonly property string kept: Memory.folder + "/clipboard"
    readonly property string lasting: kept + "/all"
    property string passing: brief // where those not pinned are
    readonly property bool last: Options.copiesLast
    onLastChanged: Qt.callLater(settle)

    // the other place was picked: they go there, and nothing stays behind
    function settle(): void {
        const to = last ? lasting : brief;
        if (!available || move.running || to === passing)
            return;
        move.command = ["sh", "-c", 'umask 077; mkdir -p "$2" && chmod 700 "$2" && for f in "$1"/*.png; do [ ! -e "$f" ] || mv -f "$f" "$2"/ || exit 1; done; : >> "$2/list.json" && chmod 600 "$2/list.json"; rm -rf "$1"', "sh", passing, to];
        move.to = to;
        move.running = true;
    }
    Process {
        id: move
        property string to
        onExited: code => {
            if (code !== 0) // they stay where they are
                return;
            root.passing = to;
            // with what was already there, from before the settings could not be read
            const there = root.read(passingList).filter(c => !root.all.some(o => o.id === c.id));
            root.keep(root.fitting([...root.all, ...there].sort((a, b) => b.at - a.at)));
            Qt.callLater(root.settle); // it may have been picked back meanwhile
        }
    }

    function pathOf(copy: var): string {
        return `${copy.pinned ? kept : passing}/${copy.id}.png`;
    }
    // code, a path, a link, a file name: shown in mono
    function isCode(text: string): bool {
        return /[{}<>;=\\|$`]|\w\(|::|->/.test(text) || /^\S*\w[\/._-]\w\S*$/.test(text.trim());
    }

    function add(copy: var): void {
        const before = all.find(c => c.id === copy.id);
        const next = [Object.assign({ pinned: before?.pinned ?? false, at: Date.now() }, copy), ...all.filter(c => c.id !== copy.id)];
        keep(fitting(next));
    }
    // no more than you want to keep, and none older
    function fitting(list: var): var {
        let loose = 0;
        return list.filter(c => c.pinned || ++loose <= Options.copies && (Options.copiesFor === 0 || Date.now() - c.at < Options.copiesFor));
    }
    function prune(): void {
        const next = fitting(all);
        if (next.length < all.length)
            keep(next);
    }
    readonly property int most: Options.copies
    onMostChanged: prune()
    Timer {
        interval: Spec.copiesEvery
        running: Options.copiesFor > 0 && root.loose > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: root.prune()
    }
    function remove(copy: var): void {
        keep(all.filter(c => c.id !== copy.id));
    }
    function pin(copy: var): void {
        const to = Object.assign({}, copy, { pinned: !copy.pinned });
        if (copy.kind === "image")
            Quickshell.execDetached(["cp", pathOf(copy), pathOf(to)]);
        keep(all.map(c => c.id === copy.id ? to : c));
    }
    function clear(): void {
        keep(all.filter(c => c.pinned));
        // the pinned have their own pictures: here nothing stays, not even what a crash left
        Quickshell.execDetached(["sh", "-c", 'rm -f "$1"/*.png "$1"/new.*', "sh", passing]);
    }
    function keep(next: var): void {
        const gone = all.filter(c => c.kind === "image" && !next.some(n => n.id === c.id && n.pinned === c.pinned));
        // a picture just pinned is still being copied from its old place
        const unused = [].concat(...gone.filter(c => !next.some(n => n.id === c.id))
            .map(c => [`${passing}/${c.id}.png`, `${kept}/${c.id}.png`]));
        if (unused.length > 0)
            Quickshell.execDetached(["rm", "-f", ...unused]);
        all = next;
        passingList.setText(JSON.stringify(next.filter(c => !c.pinned)));
        keptList.setText(JSON.stringify(next.filter(c => c.pinned)));
    }
    function take(line: string): void {
        const [kind, id, first, second] = line.split(" ");
        if (kind === "text") {
            try {
                add({ kind, id, text: decodeURIComponent(first) });
            } catch (e) {} // not utf-8: nothing to show, nothing to keep
        }
        else if (kind === "image")
            add({ kind, id, text: "", width: Number(first), height: Number(second) });
    }
    function read(view: var): var {
        try {
            return JSON.parse(view.text() || "[]");
        } catch (e) {
            return [];
        }
    }

    // the folders and the lists first, for this person only (a list that is there keeps
    // its mode when it is written); then what was there; then listen. All of
    // it after the settings are read: they say where it is
    readonly property bool told: Config.looked
    onToldChanged: Qt.callLater(begin)
    Component.onCompleted: Qt.callLater(begin)
    function begin(): void {
        if (!told || begun.running || available)
            return;
        passing = last ? lasting : brief;
        begun.running = true;
    }
    Process {
        id: begun
        // what lasted and no longer should is not left on the disk; with settings that
        // cannot be read, nobody knows whether it should
        command: ["sh", "-c", 'umask 077; [ "$1" = "$3" ] || [ -n "$4" ] || rm -rf "$3"; mkdir -p "$1" "$2" && chmod 700 "$1" "$2"; for f in "$1" "$2"; do : >> "$f/list.json"; chmod 600 "$f/list.json"; done; command -v wl-paste', "sh", root.passing, root.kept, root.lasting, Config.broken ? "keep" : ""]
        onExited: code => {
            root.all = [...root.read(passingList), ...root.read(keptList)].sort((a, b) => b.at - a.at);
            root.available = code === 0;
            root.settle();
        }
    }
    FileView {
        id: passingList
        path: root.passing + "/list.json"
        blockLoading: true
        printErrors: false
    }
    FileView {
        id: keptList
        path: root.kept + "/list.json"
        blockLoading: true
        printErrors: false
    }
    Tied {
        id: listener
        program: ["wl-paste", "--watch", "sh", Quickshell.shellPath("launcher/keep-clipboard.sh"), root.passing]
        running: root.available && !move.running
        stdout: SplitParser {
            onRead: line => root.take(line)
        }
    }
}
