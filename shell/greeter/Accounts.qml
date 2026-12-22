pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.greeter

// Who can sign in: the people in /etc/passwd, not the services. The last one who did
// comes selected.
Singleton {
    id: root

    readonly property list<string> names: passwd.text().split("\n").map(line => line.split(":"))
        .filter(p => p.length === 7 && p[2] >= 1000 && p[2] < 60000 && !/(nologin|false)$/.test(p[6]))
        .map(p => p[0]).sort()
    property int at: Math.max(0, names.indexOf(Kept.user))
    readonly property string current: names[at] ?? ""

    function turn(by: int): void {
        if (names.length > 0)
            at = (at + by + names.length) % names.length;
    }

    FileView {
        id: passwd
        path: "/etc/passwd"
        blockLoading: true
    }
}
