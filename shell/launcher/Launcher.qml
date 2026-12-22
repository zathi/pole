import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.launcher

// The launcher, the clipboard and the screenshot.
Scope {
    id: root

    readonly property bool open: Shared.open === "launcher"
    // esc never clears what was typed: it is there next time
    property string query
    property int cursor

    onOpenChanged: open ? Shared.lend(guest) : Shared.takeBack(guest)

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            Shared.toggle("launcher");
        }
    }

    Guest {
        id: guest
        name: "launcher"
        width: Spec.width
        height: root.height
        radius: Spec.radius
        dims: Spec.dims
        onDismissed: Shared.hide("launcher")
        content: View {
            id: view
            onImplicitHeightChanged: root.height = implicitHeight
            Component.onCompleted: {
                query = root.query;
                cursor = root.cursor;
                root.height = implicitHeight;
            }
            Component.onDestruction: {
                root.query = finished ? "" : query;
                root.cursor = finished ? 0 : cursor;
            }
            property bool finished: false
            onDone: {
                finished = true;
                Shared.hide("launcher");
            }
        }
    }
    property real height: 0
}
