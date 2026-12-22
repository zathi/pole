pragma Singleton

import QtQuick
import Quickshell
import qs
import qs.kit
import qs.services

// The surfaces the full island opens, by a button or by its key on any tab. Each
// one is there once its owner offers it.
Singleton {
    id: root

    readonly property var keys: ({
        [Qt.Key_S]: "screenshot",
        [Qt.Key_R]: "record",
        [Qt.Key_V]: "clipboard",
        [Qt.Key_Comma]: "settings"
    })

    function offers(surface: string): bool {
        return (Shared.offered[surface] ?? false) || (surface === "screenshot" && Niri.available);
    }
    // niri's own screenshot stands in until Pole has one
    function go(surface: string): void {
        if (!offers(surface))
            return;
        if (Shared.offered[surface]) {
            Shared.show(surface, "");
        } else {
            Shared.hide("island");
            later.start();
        }
    }

    // the island is out of the picture first
    Timer {
        id: later
        interval: Motion.delay + Motion.morph
        onTriggered: Niri.act({ Screenshot: { show_pointer: false, path: null } })
    }
}
