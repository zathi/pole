pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// What was copied, the latest first: { id, kind, text, width, height, at, pinned }.
// It is kept where a logout clears it; only the pinned are written to disk, where
// just this person can read them. Passwords from a manager are never kept.
Singleton {
    id: root

    property bool available: false
    readonly property string why: available ? "" : "The clipboard history needs wl-clipboard"
    property var all: []
    readonly property int loose: all.filter(c => !c.pinned).length

    readonly property string passing: Quickshell.env("XDG_RUNTIME_DIR") + "/pole/clipboard"
    readonly property string kept: Memory.folder + "/clipboard"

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

    // the folders first, for this person only; then what was there; then listen
    Process {
        command: ["sh", "-c", 'umask 077; mkdir -p "$1" "$2" && chmod 700 "$1" "$2"; command -v wl-paste', "sh", root.passing, root.kept]
        running: true
        onExited: code => {
            root.all = [...root.read(passingList), ...root.read(keptList)].sort((a, b) => b.at - a.at);
            root.available = code === 0;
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
        running: root.available
        stdout: SplitParser {
            onRead: line => root.take(line)
        }
    }
}
