import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// The live picture of a screen or a window, as a PipeWire node. The same as the
// dock's (shell/pills/Stream.qml), which only does windows: the two should be one
// in shell/services. niri streams until it is told to stop, whoever asked, so a
// small program holds the session and stops it when its input closes, also when
// Pole is killed.
Scope {
    id: root

    required property string target // "screen DP-3" or "window 12"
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
                case $1 in
                    screen) call "$session" "$api.Session" RecordMonitor 'sa{sv}' "$2" 1 cursor-mode u 0 ;;
                    window) call "$session" "$api.Session" RecordWindow 'a{sv}' 2 window-id t "$2" cursor-mode u 0 ;;
                esac > /dev/null
                call "$session" "$api.Session" Start
                cat > /dev/null
                call "$session" "$api.Session" Stop
            ) <&3 &
            exec 3<&-
            wait
        `, "sh", root.target.split(" ")[0], root.target.slice(root.target.indexOf(" ") + 1)]
        stdout: SplitParser {
            onRead: line => {
                root.session = Number(line);
                Casts.hide(root.session);
            }
        }
    }
    Component.onDestruction: if (session >= 0) Casts.release(session)
}
