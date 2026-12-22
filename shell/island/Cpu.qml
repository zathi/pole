pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.island

// The processor's temperature, from the kernel's own sensor, read only while something
// shows it.
Singleton {
    id: root

    property int users: 0
    readonly property int degrees: users > 0 ? Math.round(Number(now.text()) / 1000) : 0 // 0 when unknown

    // The numbers of hwmon change from one start of the computer to the next, so the
    // sensor is found by name: AMD, Intel, then the boards that have a single one.
    property string file
    Tied {
        program: ["sh", "-c", `cd /sys/class/hwmon && for want in "zenpower Tdie" "k10temp Tdie" "k10temp Tctl" "coretemp Package id 0" "cpu_thermal "; do
            for input in hwmon*/temp*_input; do
                read -r name < "\${input%/*}/name" && label= && { [ ! -e "\${input%_input}_label" ] || read -r label < "\${input%_input}_label"; }
                [ "$name $label" = "$want" ] && echo "$PWD/$input" && exit
            done
        done`]
        running: true
        stdout: SplitParser { onRead: line => root.file = line }
    }

    FileView {
        id: now
        path: root.file
        printErrors: false
    }
    // files in /sys do not announce changes
    Timer {
        interval: Spec.cpuEvery
        running: root.users > 0 && root.file !== ""
        repeat: true
        triggeredOnStart: true
        onTriggered: now.reload()
    }
}
