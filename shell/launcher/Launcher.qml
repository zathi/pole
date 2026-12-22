import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.launcher

// The launcher, the clipboard and the screenshot.
Scope {
    id: root

    // esc never clears what was typed: it is there next time
    property string query
    property int cursor
    // keeps what is copied from the start, not from the first look
    readonly property int copied: Copies.all.length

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

        readonly property bool open: Shared.open === name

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
        content: View {
            property bool finished: false

            onImplicitHeightChanged: launcher.height = implicitHeight
            Component.onCompleted: {
                query = root.query;
                cursor = root.cursor;
                launcher.height = implicitHeight;
            }
            Component.onDestruction: {
                root.query = finished ? "" : query;
                root.cursor = finished ? 0 : cursor;
            }
            onDone: {
                finished = true;
                Shared.hide("launcher");
            }
        }
    }
    Grown {
        id: clipboard
        name: "clipboard"
        content: ClipboardView {
            onImplicitHeightChanged: clipboard.height = implicitHeight
            Component.onCompleted: clipboard.height = implicitHeight
            onDone: Shared.hide("clipboard")
        }
    }
}
