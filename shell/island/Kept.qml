pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// What outlives a restart of the shell: only what you started or the shell
// counted. The rest is read again from where it comes from.
Singleton {
    id: root

    property var data: ({})
    // the niri you are logged in to; another one means a new session
    readonly property string session: (Quickshell.env("NIRI_SOCKET") ?? "").split("/").pop()

    function set(name: string, value: var): void {
        data = Object.assign({}, data, { [name]: value });
        file.setText(JSON.stringify(data));
    }

    FileView {
        id: file
        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/pole/state.json`
        blockLoading: true // the first frame depends on it
        atomicWrites: true
        printErrors: false
    }
    Component.onCompleted: {
        try {
            const kept = JSON.parse(file.text() || "{}");
            if (kept && typeof kept === "object" && !Array.isArray(kept))
                data = kept;
        } catch (error) {
            console.warn("state:", error);
        }
    }
}
