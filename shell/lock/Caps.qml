pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Whether caps lock is on. Qt does not tell, so it starts from the keyboard's
// light and then follows what is typed.
Singleton {
    id: root

    property bool on: false

    function look(): void {
        light.running = true;
    }
    function follow(event: var): void {
        if (event.key === Qt.Key_CapsLock)
            on = !on;
        else if (event.text.toLowerCase() !== event.text.toUpperCase())
            on = (event.text === event.text.toUpperCase()) !== Boolean(event.modifiers & Qt.ShiftModifier);
    }

    Process {
        id: light
        command: ["sh", "-c", "cat /sys/class/leds/*::capslock/brightness 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: root.on = /[1-9]/.test(text)
        }
    }
}
