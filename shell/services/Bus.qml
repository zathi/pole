pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Who is on D-Bus. Quickshell's modules keep their defaults when the program
// behind them is missing, so this is how a service knows it is not there.
Singleton {
    id: root

    readonly property bool ready: system.ready && session.ready

    // the pid behind a name, or 0
    function systemOwner(name: string): int {
        return system.owners[name] ?? 0;
    }
    function sessionOwner(name: string): int {
        return session.owners[name] ?? 0;
    }

    component Watch: Scope {
        id: watch

        required property string bus // "system" or "user", as busctl calls them
        required property list<string> names
        property var owners: ({})
        property bool ready: false

        Process {
            id: list
            command: ["busctl", "--" + watch.bus, "--json=short", "list"]
            running: true
            stdout: StdioCollector {
                onStreamFinished: {
                    const owners = {};
                    // empty when there is no bus at all
                    for (const entry of JSON.parse(text || "[]"))
                        if (watch.names.includes(entry.name) && entry.pid)
                            owners[entry.name] = entry.pid;
                    watch.owners = owners;
                    watch.ready = true;
                }
            }
        }
        Process {
            command: ["dbus-monitor", watch.bus === "system" ? "--system" : "--session"].concat(
                watch.names.map(name => "type='signal',sender='org.freedesktop.DBus',"
                    + `member='NameOwnerChanged',arg0='${name}'`))
            running: true
            stdout: SplitParser {
                onRead: settle.restart()
            }
        }
        Timer {
            id: settle
            interval: Steps.settle
            onTriggered: list.running = true
        }
    }

    Watch {
        id: system
        bus: "system"
        names: [
            "org.freedesktop.UPower",
            "org.freedesktop.UPower.PowerProfiles",
            "org.freedesktop.NetworkManager",
            "org.bluez"
        ]
    }
    Watch {
        id: session
        bus: "user"
        names: ["org.freedesktop.Notifications", "org.kde.StatusNotifierWatcher"]
    }
}
