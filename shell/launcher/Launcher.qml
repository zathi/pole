import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.launcher

// The launcher, the clipboard, the screenshot and the recording.
Scope {
    id: root

    // esc never clears what was typed: it is there next time
    property string query
    property int cursor

    // Where the launcher opens, decided only here: "dock", over the dock, on a screen
    // that has one, whoever opened it; "island", the island turning into it, on one
    // that has none; "centre", the middle of the screen, without the island. The other modes of the shell add their place in this function.
    function place(page: string, output: string): string {
        // the tiles take the place of the Mod panel, whatever else is on
        if (Options.tiles)
            return "centre";
        return page === "dock" || Shared.docks?.[output] ? "dock" : Options.island ? "island" : "centre";
    }
    readonly property string at: Shared.open === "launcher" ? place(Shared.page, Shared.output) : ""

    // What is typed on the Mod panel before the launcher is there. With nothing left of
    // it, the panel comes back.
    property bool typedOn: false
    function edited(text: string, erased: int, more: string): string {
        return (erased < 0 ? "" : text.slice(0, text.length - erased)) + more;
    }
    onAtChanged: typedOn = at !== "" && Shared.handing
    Connections {
        target: Shared
        function onTyped(erased: int, more: string): void {
            root.query = root.edited(root.query, erased, more);
            root.cursor = root.query.length;
        }
    }

    // keeps what is copied from the start, not from the first look
    readonly property int copied: Copies.all.length
    // and has the small wallpapers before they are looked for
    readonly property bool shrunk: Thumbs.idle

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            Shared.toggle("launcher");
        }
    }
    IpcHandler {
        target: "clipboard"

        function toggle(): void {
            Shared.toggle("clipboard");
        }
    }

    Screenshot {}

    // One of the two shapes that grow from the island. As high as what it holds.
    component Grown: Guest {
        id: grown

        property bool open: Shared.open === name

        onOpenChanged: open ? Shared.lend(grown) : Shared.takeBack(grown)
        width: Spec.width
        radius: Spec.radius
        dims: Spec.dims
        onDismissed: Shared.hide(name)
        Component.onCompleted: Shared.offer(name)
    }

    Grown {
        id: launcher
        name: "launcher"
        open: root.at === "island"
        content: view
    }
    Floating {
        id: floating
        name: "launcher"
        at: root.at === "island" ? "" : root.at
        content: view
    }
    Component {
        id: view

        View {
            id: shown
            property bool finished: false // something was opened
            property int frames: 0
            readonly property bool live: root.at !== ""
            onLiveChanged: {
                frames = 0;
                if (live && finished) {
                    // opened again before it was gone
                    finished = false;
                    renew();
                    query = root.query;
                    cursor = root.cursor;
                }
                inherit();
            }
            // in the middle of what was typed, or there is nothing to say
            function inherit(): void {
                if (live && Shared.handing)
                    Shared.heir = field;
                else if (Shared.heir === field)
                    Shared.heir = null;
            }
            onQueryChanged: if (query === "" && live && !finished && root.typedOn) Shared.show("mod", "")

            Connections {
                target: Shared
                function onTyped(erased: int, more: string): void {
                    shown.query = root.edited(shown.query, erased, more);
                    shown.cursor = shown.query.length;
                }
            }
            Connections {
                target: Shared.handing && shown.live ? shown.Window.window : null
                function onFrameSwapped(): void {
                    if (++shown.frames === 2)
                        Shared.drawn = true;
                }
            }
            onImplicitHeightChanged: launcher.height = implicitHeight
            Component.onCompleted: {
                low = root.at === "dock"; // and it stays so while it folds
                query = root.query;
                cursor = root.cursor;
                inherit();
                launcher.height = implicitHeight;
            }
            Component.onDestruction: {
                if (Shared.heir === field)
                    Shared.heir = null;
                if (finished)
                    return;
                root.query = query;
                root.cursor = cursor;
            }
            onDone: {
                finished = true;
                root.query = "";
                root.cursor = 0;
                floating.toward = middle;
                Shared.hide("launcher");
            }
        }
    }
    Grown {
        id: clipboard
        name: "clipboard"
        open: Options.island && !Options.tiles && Shared.open === name
        content: copies
    }
    Floating {
        name: "clipboard"
        at: (!Options.island || Options.tiles) && Shared.open === name ? "centre" : ""
        content: copies
    }
    Component {
        id: copies

        ClipboardView {
            onImplicitHeightChanged: clipboard.height = implicitHeight
            Component.onCompleted: clipboard.height = implicitHeight
            onDone: Shared.hide("clipboard")
        }
    }
}
