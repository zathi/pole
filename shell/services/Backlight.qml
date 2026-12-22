pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// The built-in screen's backlight, in percent. No external screens, by design.
Singleton {
    id: root

    readonly property bool available: device !== "" && top > 0
    readonly property string why: available ? "" : "this screen has no brightness control"

    // elsewhere only to test on a computer without one
    readonly property string folder: Quickshell.env("POLE_BACKLIGHT") || "/sys/class/backlight"
    property string device
    readonly property int raw: Number(now.text())
    readonly property int top: Number(max.text())
    readonly property int percent: available ? Math.round(raw / top * 100) : 0

    // systemd-logind writes it for the person at the screen: no group, no polkit rule
    function set(to: int): void {
        if (!available)
            return;
        // the lowest step, not 0, which turns some panels off
        const value = Math.max(1, Math.round(Math.max(0, Math.min(100, to)) / 100 * top));
        Quickshell.execDetached(["busctl", "call", "org.freedesktop.login1", "/org/freedesktop/login1/session/auto",
            "org.freedesktop.login1.Session", "SetBrightness", "ssu", "backlight", device, String(value)]);
    }
    // false at the end, where the kerb takes the push
    function step(up: bool, small: bool): bool {
        const to = Steps.from(percent, up, small);
        if (!available || to === percent)
            return false;
        set(to);
        return true;
    }

    Process {
        command: ["ls", root.folder]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.device = text.trim().split("\n")[0]
        }
    }
    FileView {
        id: max
        path: root.device ? `${root.folder}/${root.device}/max_brightness` : ""
        blockLoading: true
        printErrors: false
    }
    FileView {
        id: now
        path: root.device ? `${root.folder}/${root.device}/brightness` : ""
        blockLoading: true
        printErrors: false
    }
    // files in /sys do not announce changes, udev does
    Process {
        command: ["udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        running: root.device !== ""
        stdout: SplitParser {
            onRead: now.reload()
        }
    }
}
