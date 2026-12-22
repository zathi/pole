import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.config
import qs.launcher

// Opens your apps once in each login, in their order, when the shell is up. The
// mark goes away with the session, so a restart of Pole opens nothing again.
Scope {
    id: root

    Process {
        id: first
        command: ["sh", "-c", 'mkdir -p "$1" && mkdir "$1/opened-$XDG_SESSION_ID"', "sh", Quickshell.env("XDG_RUNTIME_DIR") + "/pole"]
        running: Shared.started
        stderr: StdioCollector {} // it is there already: not the first
        onExited: code => {
            if (code !== 0)
                return;
            for (const id of Config.base.openAtLogin) {
                const app = Apps.find(id);
                if (app)
                    Apps.launch(app);
                else
                    console.warn("open at login: there is no app called", id);
            }
        }
    }
}
