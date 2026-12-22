pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.greeter

// Who came in last, and to which session each one goes. Nothing else is kept.
Singleton {
    id: root

    property string user
    property var sessions: ({})

    function keep(name: string, session: string): void {
        user = name;
        sessions = Object.assign({}, sessions, { [name]: session });
        file.setText(JSON.stringify({ user, sessions }) + "\n");
    }

    FileView {
        id: file
        path: Options.state + "/last.json"
        blockLoading: true
        blockWrites: true // the login ends right after
        printErrors: false
        onLoaded: {
            try {
                const kept = JSON.parse(text());
                root.user = String(kept.user ?? "");
                root.sessions = kept.sessions ?? {};
            } catch (error) {
                console.warn("last.json cannot be read:", error);
            }
        }
    }
}
