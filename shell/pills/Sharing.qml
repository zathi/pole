pragma Singleton

import Quickshell
import qs.services

// Which screens someone is watching right now. A shared window counts for the
// screen it is on, and a stream that does not say what it shows, for all.
Singleton {
    readonly property var live: Casts.list.filter(c => c.live)
    readonly property bool on: Casts.live

    function shows(output: string): bool {
        return live.some(c => {
            if (c.target?.Output)
                return c.target.Output.name === output;
            const window = Niri.windows[c.target?.Window?.id];
            return !window || Niri.workspaces.find(w => w.id === window.workspace_id)?.output === output;
        });
    }
}
