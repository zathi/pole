import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services
import qs.dialogs

// An app wants to share the screen. pole-portal asks on this socket and waits
// for one line (native/dialogs/portal.c). Closing it, on either side, is a no.
Scope {
    id: root

    property var asks: [] // { socket, types, app }, the oldest first
    readonly property var ask: asks[0] ?? null
    property var shown: ({ types: 0, app: "" }) // stays while the dialog folds
    property int turn: 0

    // read again when the list of apps changes
    readonly property bool listed: DesktopEntries.applications.values.length > 0
    readonly property var entry: !listed || shown.app === "" ? null : DesktopEntries.byId(shown.app) ?? DesktopEntries.heuristicLookup(shown.app)
    readonly property string name: entry?.name || shown.app || "An app"
    readonly property bool screens: (shown.types & 1) !== 0
    readonly property bool windows: (shown.types & 2) !== 0

    onAskChanged: if (ask) {
        shown = { types: ask.types, app: ask.app };
        turn++;
    }

    // "screen DP-3", "window 12" or ""
    function answer(what: string): void {
        const socket = ask?.socket;
        if (!socket)
            return;
        socket.write((what || "no") + "\n");
        socket.flush();
        forget(socket);
    }
    function forget(socket: var): void {
        if (asks.some(a => a.socket === socket))
            asks = asks.filter(a => a.socket !== socket);
    }

    SocketServer {
        active: true
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/pole-share.sock"
        handler: Socket {
            id: socket
            parser: SplitParser {
                onRead: line => {
                    const [, types, app] = line.match(/^share ([1-3]) ([\w.-]*)$/) ?? [];
                    if (types)
                        root.asks = [...root.asks, { socket, types: Number(types), app }];
                    else
                        socket.connected = false;
                }
            }
            onConnectedChanged: if (!connected) root.forget(socket)
        }
    }

    Asking {
        id: guest
        name: "share"
        open: root.ask !== null
        width: Spec.shareWidth
        flag: "ask"
        onDismissed: root.answer("")
        content: ShareView {
            share: root
            onImplicitHeightChanged: guest.fit(implicitHeight)
            Component.onCompleted: guest.fit(implicitHeight)
        }
    }
}
