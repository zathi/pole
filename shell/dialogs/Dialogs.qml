import QtQuick
import Quickshell
import Quickshell.Io
import qs.dialogs

// Polkit, pairing and the share picker. An app
// that stops answering has no dialog yet: niri does not say which one did.
Scope {
    id: root

    // Polkit and BlueZ are the whole computer's, not a test bench's: a Pole with a
    // runtime folder of its own must not answer for the real session.
    readonly property bool real: /^\/run\/user\/\d+$/.test(Quickshell.env("XDG_RUNTIME_DIR") ?? "")

    // The password window is one per session, so the computer says whether it is
    // Pole's: programs.pole.polkitAgent puts this file there.
    FileView {
        id: wanted
        path: "/etc/pole/polkit-agent"
        blockLoading: true
        printErrors: false
    }

    Loader {
        id: agent
        active: root.real && wanted.loaded
        source: "Agent.qml"
    }
    Polkit { flow: agent.item?.flow ?? null }

    Pairing { on: root.real }
    Share {}

    IpcHandler {
        target: "polkit"

        // who asks for the password when something needs an administrator
        function status(): string {
            return !root.real ? "off: this pole has a runtime folder of its own"
                : !wanted.loaded ? "off: programs.pole.polkitAgent is not on"
                : agent.item?.isRegistered ? "pole" : "not pole: another agent was here first, or polkit does not answer";
        }
    }
}
