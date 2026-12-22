pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.panels

// A colour from the screen: niri lets you point at one, and it is copied. It
// outlives the panel that asked, which must be gone from the screen first.
Singleton {
    function start(): void {
        wait.restart();
    }

    Timer {
        id: wait
        interval: Motion.morph + Spec.clear
        onTriggered: picker.running = true
    }
    Process {
        id: picker
        command: ["niri", "msg", "-j", "pick-color"]
        stdout: StdioCollector {
            onStreamFinished: {
                let rgb = null;
                try {
                    rgb = JSON.parse(text)?.rgb;
                } catch (error) {
                    return; // it was called off
                }
                if (!rgb)
                    return;
                const hex = "#" + rgb.map(c => Math.round(c * 255).toString(16).padStart(2, "0")).join("");
                Quickshell.execDetached(["wl-copy", hex]);
                Shared.finished(`${hex} copied`);
            }
        }
    }
}
