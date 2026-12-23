pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.kit
import qs.services
import qs.settings

// This computer, read from the kernel's and the system's own files. The meters
// only while something shows them.
Singleton {
    id: root

    property int users: 0
    property var facts: ({}) // { os, kernel, cpu, niri }
    property var generations: [] // { number, date, version, now, booted }, the newest first
    property real disk: 0
    property string diskText
    property real memory: 0
    property string memoryText
    property real busy: 0
    property var ticks: [0, 0]
    readonly property string version: version.text().trim()
    readonly property string uptime: {
        const minutes = Math.floor(parseFloat(up.text()) / 60) || 0;
        const [d, h, m] = [Math.floor(minutes / 1440), Math.floor(minutes / 60) % 24, minutes % 60];
        return [d > 0 ? `${d} d` : "", h > 0 ? `${h} h` : "", `${m} min`].filter(t => t !== "").join(" ");
    }

    // nothing that names you or this computer: it is made to be pasted where others read it
    readonly property string summary: [["System", facts.os], ["Kernel", facts.kernel], ["Compositor", facts.niri], ["Pole", root.version],
        ["Processor", facts.cpu], ["Graphics", Hardware.cards.map(c => `${c.name}, driver ${c.driver}`).join("; ")], ["Memory", memoryText], ["Screens", screens]].filter(l => l[1]).map(l => l.join(": ")).join("\n")
    readonly property string screens: Quickshell.screens.map(s => `${s.width} × ${s.height}`).join(", ")

    // some of it, in the unit of the whole: "3.1 / 16 GiB"
    function part(some: real, all: real): string {
        const gib = [some, all].map(bytes => bytes / 1024 ** 3);
        return `${gib[0].toFixed(gib[0] < 100 ? 1 : 0)} / ${gib[1].toFixed(gib[1] < 10 ? 1 : 0)} GiB`;
    }
    // of a disk, in thousands, as its box says it
    function sold(bytes: real): string {
        return bytes >= 995e9 ? `${Number((bytes / 1e12).toFixed(1))} TB` : `${Math.round(bytes / 1e9)} GB`;
    }
    function refresh(): void {
        ask.running = true;
    }

    FileView {
        id: version
        path: Quickshell.shellPath("../VERSION")
        blockLoading: true
        printErrors: false
    }
    FileView {
        id: up
        path: "/proc/uptime"
        blockLoading: true
        printErrors: false
    }
    FileView {
        id: mem
        path: "/proc/meminfo"
        printErrors: false
        onLoaded: {
            const of = name => Number(text().match(new RegExp(`^${name}:\\s+(\\d+)`, "m"))?.[1] ?? 0) * 1024;
            const total = of("MemTotal"), used = total - of("MemAvailable");
            root.memory = total > 0 ? used / total : 0;
            root.memoryText = root.part(used, total);
        }
    }
    FileView {
        id: stat
        path: "/proc/stat"
        printErrors: false
        onLoaded: {
            const all = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const total = all.reduce((a, b) => a + b, 0), idle = all[3] + all[4];
            const [before, rested] = root.ticks;
            if (before > 0 && total > before)
                root.busy = 1 - (idle - rested) / (total - before);
            root.ticks = [total, idle];
        }
    }
    Timer {
        interval: Spec.meterEvery
        running: root.users > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            up.reload();
            mem.reload();
            stat.reload();
        }
    }

    Process {
        id: ask
        command: ["sh", "-c", `. /etc/os-release; echo "os $PRETTY_NAME"; echo "kernel $(uname -r)"
            echo "cpu $(sed -n 's/^model name[^:]*: //p;T;q' /proc/cpuinfo)"
            echo "niri $(niri --version 2>/dev/null)"
            echo "disk $(df -B1 --output=used,size /nix/store | tail -1)"
            cd /nix/var/nix/profiles 2>/dev/null || exit 0
            now=$(readlink -f /run/current-system) booted=$(readlink -f /run/booted-system)
            for link in $(ls -d system-*-link | sort -t- -k2 -rn | head -n "$1"); do
                to=$(readlink -f "$link")
                echo "generation $(echo "$link" | cut -d- -f2) $(stat -c %Y "$link") $([ "$to" = "$now" ] && echo 1 || echo 0) $([ "$to" = "$booted" ] && echo 1 || echo 0) $(cat "$to/nixos-version" 2>/dev/null)"
            done`, "sh", Spec.generations]
        stdout: StdioCollector {
            onStreamFinished: {
                const facts = {}, made = [];
                for (const line of text.split("\n")) {
                    const at = line.indexOf(" ");
                    const [what, said] = [line.slice(0, at), line.slice(at + 1).trim()];
                    if (what === "generation") {
                        const words = said.split(" ");
                        const [number, date, now, booted] = words;
                        made.push({ number, date: `${Qt.formatDate(new Date(date * 1000), "d MMM")}, ${Dates.time(new Date(date * 1000))}`, now: now === "1", booted: booted === "1", version: words[4] ?? "" });
                    } else if (what === "disk") {
                        const [used, size] = said.split(/\s+/).map(Number);
                        root.disk = size > 0 ? used / size : 0;
                        root.diskText = size > 0 ? `${root.sold(used)} / ${root.sold(size)}`.replace(/ (.B)( .* \1)$/, "$2") : "";
                    } else if (what !== "")
                        facts[what] = said;
                }
                root.facts = facts;
                root.generations = made;
            }
        }
    }
}
