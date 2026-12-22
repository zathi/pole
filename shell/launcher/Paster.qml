pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// Puts something on the clipboard, and types the paste keys in the window that
// gets the keyboard back.
Singleton {
    id: root

    property int tries: 0

    // through its input: a long text does not fit in a command
    function copy(text: string): void {
        source.text = text;
        source.running = true;
    }
    function copyImage(path: string): void {
        Quickshell.execDetached(["sh", "-c", 'wl-copy --type image/png < "$1"', "sh", path]);
    }
    // call it after closing: niri says no window has the keyboard until ours let go
    function paste(): void {
        tries = 0;
        wait.restart();
    }
    function press(): void {
        const window = Niri.focusedWindow;
        if (!window) {
            if (++tries < Spec.pasteTries)
                wait.restart();
            return;
        }
        // in a terminal ctrl v is something else
        const terminal = Apps.of(window)?.categories.includes("TerminalEmulator") ?? false;
        Quickshell.execDetached(["wtype", ...(terminal ? ["-M", "ctrl", "-M", "shift", "-k", "v"] : ["-M", "ctrl", "-k", "v"])]);
    }

    Process {
        id: source
        property string text
        command: ["wl-copy", "--type", "text/plain"]
        stdinEnabled: true
        onStarted: {
            write(text);
            stdinEnabled = false; // the end of the text
        }
        onExited: stdinEnabled = true
    }
    Timer {
        id: wait
        interval: Spec.pasteWait
        onTriggered: root.press()
    }
}
