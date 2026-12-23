pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Warmer screens between two hours. wlsunset does it, through the compositor, for as
// long as it runs: Pole keeps the hours, and it only ever has the one temperature.
Singleton {
    id: root

    readonly property bool wanted: Config.now.nightLight
    readonly property bool due: wanted && Config.within(clock.hours * 60 + clock.minutes,
        Config.minutes(Config.now.nightFrom), Config.minutes(Config.now.nightTo))
    readonly property int warmth: Config.now.nightWarmth // kelvin
    property string why // it could not, or ""

    onWarmthChanged: again()
    onDueChanged: again()
    Component.onCompleted: again()

    // from the start: the one that runs ends first, and brings the colours back
    property bool turning: false
    function again(): void {
        why = "";
        if (filter.running) {
            turning = true;
            filter.running = false;
        } else {
            filter.running = due;
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
        enabled: root.wanted
    }
    Tied {
        id: filter
        // the same from noon to noon; the day, a kelvin more, is one minute long
        program: ["wlsunset", "-t", String(root.warmth), "-T", String(root.warmth + 1), "-S", "12:00", "-s", "12:01"]
        onExited: {
            const asked = root.turning;
            root.turning = false;
            if (asked && root.due)
                Qt.callLater(root.again);
            else if (root.due && root.why === "")
                root.why = "wlsunset stopped";
        }
        stderr: SplitParser {
            onRead: line => {
                if (line.includes("doesn't support"))
                    root.why = "The compositor does not let programs change the colours of a screen";
                else if (/gamma control of output .* failed/.test(line))
                    root.why = "A screen cannot do it, or another program is doing it";
                else if (line.includes("No such file"))
                    root.why = "It needs wlsunset, which comes with Pole's package";
            }
        }
    }
}
