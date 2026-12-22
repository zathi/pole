import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// The live picture of one window, as a PipeWire node. niri only streams a window
// through its screencast, over D-Bus, and keeps the session until it is told to
// stop, whoever asked. So a small program holds it. The inner part of it waits
// for its input to close, which happens when this goes away and also when Pole
// is killed, and then stops the session.
Scope {
    id: root

    required property int window
    property int session: -1
    readonly property int node: session < 0 ? 0
        : Niri.casts.find(c => c.session_id === session && c.pw_node_id)?.pw_node_id ?? 0

    Process {
        running: true
        stdinEnabled: true
        command: ["sh", "-c", `
            exec 3<&0
            (
                api=org.gnome.Mutter.ScreenCast
                call() { busctl --user call "$api" "$@" 2> /dev/null; }
                session=$(call /org/gnome/Mutter/ScreenCast "$api" CreateSession 'a{sv}' 0 | cut -d'"' -f2)
                [ -n "$session" ] || exit
                trap '' PIPE
                echo "\${session##*/u}"
                call "$session" "$api.Session" RecordWindow 'a{sv}' 2 window-id t "$1" cursor-mode u 0 > /dev/null
                call "$session" "$api.Session" Start
                cat > /dev/null
                call "$session" "$api.Session" Stop
            ) <&3 &
            exec 3<&-
            wait
        `, "sh", String(root.window)]
        stdout: SplitParser {
            onRead: line => {
                root.session = Number(line);
                Casts.own = [...Casts.own, root.session];
            }
        }
    }
    Component.onDestruction: Casts.own = Casts.own.filter(s => s !== session)
}
