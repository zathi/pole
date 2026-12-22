pragma Singleton

import QtQuick
import Quickshell
import qs.services

// Puts something on the clipboard, and types the paste keys in the window that
// gets the keyboard back.
Singleton {
    id: root

    property var keys: []

    function copy(text: string): void {
        Quickshell.execDetached(["wl-copy", "--", text]);
    }
    // call it after closing: the window needs a moment to have the keyboard
    function paste(): void {
        const window = Niri.focusedWindow;
        if (!window)
            return;
        // in a terminal ctrl v is something else
        const terminal = Apps.of(window)?.categories.includes("TerminalEmulator") ?? false;
        keys = terminal ? ["-M", "ctrl", "-M", "shift", "-k", "v"] : ["-M", "ctrl", "-k", "v"];
        wait.restart();
    }

    Timer {
        id: wait
        interval: Spec.pasteWait
        onTriggered: Quickshell.execDetached(["wtype", ...root.keys])
    }
}
