import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// What the system asks of the lock: "loginctl lock-session", and to be ready
// before the machine sleeps. While hold is on, sleep waits until release().
Scope {
    id: root

    property bool hold: false
    property bool held: true
    property bool going: false // sleep is waiting for us

    // logind writes a session's id into its path, a leading digit as its code
    readonly property string session: {
        const id = Quickshell.env("XDG_SESSION_ID") ?? "";
        return id.replace(/^\d|[^A-Za-z0-9]/g, c => "_" + c.charCodeAt(0).toString(16).padStart(2, "0"));
    }

    signal lock
    signal unlock
    signal sleeping

    function release(): void {
        if (going)
            held = false;
    }

    Tied {
        id: watch
        property bool sleepNext: false

        running: true
        program: ["dbus-monitor", "--system",
            "type='signal',sender='org.freedesktop.login1',interface='org.freedesktop.login1.Session'",
            "type='signal',sender='org.freedesktop.login1',member='PrepareForSleep'"]
        stdout: SplitParser {
            onRead: line => {
                if (line.startsWith("signal")) {
                    const member = line.match(/member=(\w+)/)?.[1];
                    const ours = root.session === "" || line.includes(`/session/${root.session};`);
                    watch.sleepNext = member === "PrepareForSleep";
                    if (member === "Lock" && ours)
                        root.lock();
                    else if (member === "Unlock" && ours)
                        root.unlock();
                } else if (watch.sleepNext && /boolean (true|false)/.test(line)) {
                    watch.sleepNext = false;
                    root.going = line.includes("true");
                    if (root.going)
                        root.sleeping();
                    else {
                        root.held = true; // awake again
                        Chimes.woke();
                    }
                }
            }
        }
    }
    Tied {
        running: root.hold && root.held
        program: ["systemd-inhibit", "--what=sleep", "--mode=delay", "--who=pole",
            "--why=locks the screen first", "sleep", "infinity"]
    }
}
