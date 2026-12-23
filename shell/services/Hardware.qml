pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// What this computer is made of. hardware.sh reads it, without root, only while
// something shows it: add one to users, and take it away after. What a computer does
// not say is "" or 0, or not in the list.
Singleton {
    id: root

    property int users: 0
    readonly property int every: 3000 // ms, between two readings of what changes

    property var cpu: ({ name: "", cores: 0, threads: 0, ghz: 0 })
    property var board: ({ name: "", bios: "" }) // bios: version, date
    property string model // of a laptop, or a computer that came whole
    property var memory: ({ size: 0, kind: "", speed: 0, slots: 0, modules: [] }) // modules: { size, name }
    property var disks: [] // { id, name, size, kind, usb }; kind: NVMe, SSD, HDD, USB
    property var cards: [] // { id, name, driver }

    // by the id of a card: { busy, used, size, heat, watts, asleep }, each -1 when it is not known
    property var live: ({})
    property real heat: 0 // of the processor, in °C
    property var diskHeat: ({}) // by the id of a disk, in °C

    readonly property bool ready: cpu.name !== ""

    onUsersChanged: {
        if (users > 0 && !ready)
            still.running = true;
        if (users === 0)
            live = {}; // it is old by the time someone looks again
    }

    // what a maker writes when there is nothing to say
    function said(text: string): string {
        const t = (text ?? "").replace(/\s+/g, " ").trim();
        return /^(unknown|none|default string|to be filled.*|system product name|system manufacturer|not (specified|applicable)|o\.?e\.?m\.?|0+)$/i.test(t) ? "" : t;
    }
    // "ASUSTeK COMPUTER INC." is ASUS to everyone
    function maker(text: string): string {
        const t = said(text);
        return /^asus/i.test(t) ? "ASUS" : /^micro-star/i.test(t) ? "MSI" : /^gigabyte/i.test(t) ? "Gigabyte"
            : t.replace(/,?\s+(inc|corp|corporation|co|ltd|limited|computer|technology|electronics)\b\.?.*$/i, "");
    }
    function together(maker: string, name: string): string {
        return name.toLowerCase().startsWith(maker.toLowerCase()) ? name : `${maker} ${name}`.trim();
    }
    // the name people know is in the brackets: "XX100 [Maker Model 100]"
    function cardName(vendor: string, own: string, listed: string): string {
        const from = ({ "0x10de": "NVIDIA", "0x1002": "AMD", "0x8086": "Intel" })[vendor] ?? "";
        const name = listed.match(/\[([^\]]+)\]\s*$/)?.[1] ?? (own || listed);
        return name ? together(from, name) : from ? `${from} graphics` : "Graphics";
    }
    function number(text: string): real {
        const n = parseFloat(text);
        return isNaN(n) ? -1 : n;
    }

    function takeStill(text: string): void {
        const found = { cards: [], disks: [] }, modules = {};
        for (const line of text.split("\n")) {
            const [kind, a = "", b = "", c = "", d = "", e = "", f = ""] = line.split("\t");
            if (kind === "cpu")
                found.cpu = { name: a.replace(/\((R|TM)\)/gi, "").replace(/\s+(CPU\s+)?@.*$|\s+\d+-Core Processor.*$|\s+with Radeon.*$/i, "").replace(/\s+/g, " ").trim(),
                    cores: Number(b) || 0, threads: Number(c) || 0, ghz: (Number(d) || 0) / 1e6 };
            else if (kind === "gpu")
                found.cards.push({ id: a, name: cardName(b, e, f), driver: `${c}${d ? " " + d : ""}` });
            else if (kind === "board")
                found.board = { name: said(b) ? together(maker(a), said(b)) : "", bios: [said(c), said(d)].filter(t => t).join(", ") };
            else if (kind === "model")
                found.model = said(b) ? together(maker(a), said(b)) : "";
            else if (kind === "slots")
                found.slots = Number(a) || 0;
            else if (kind === "module")
                (modules[a] = modules[a] ?? {})[b] = c;
            else if (kind === "disk")
                found.disks.push({ id: a, name: said(b) || a, size: Number(c) * 512, usb: e === "1",
                    kind: e === "1" ? "USB" : a.startsWith("nvme") ? "NVMe" : d === "1" ? "HDD" : "SSD" });
        }
        const there = Object.values(modules).filter(m => Number(m.SIZE) > 0);
        memory = {
            size: there.reduce((sum, m) => sum + Number(m.SIZE), 0),
            kind: said(there[0]?.TYPE), speed: Number(there[0]?.CONFIGURED_SPEED_MTS) || 0, slots: found.slots ?? 0,
            modules: there.map(m => ({ size: Number(m.SIZE), name: [maker(m.MANUFACTURER), said(m.PART_NUMBER)].filter(t => t).join(" ") }))
        };
        board = found.board ?? board;
        model = found.model ?? "";
        disks = found.disks;
        cards = found.cards;
        cpu = found.cpu ?? cpu;
    }
    function takeLive(text: string): void {
        const now = {}, warm = {};
        let hot = 0;
        for (const line of text.split("\n")) {
            const [kind, a, b, c, d, e, f] = line.split("\t");
            if (kind === "asleep")
                now[a] = { busy: -1, used: -1, size: -1, heat: -1, watts: -1, asleep: true };
            else if (kind === "nvidia") // its address has a longer first part
                now[a.toLowerCase().slice(-12)] = { busy: number(b), used: mib(c), size: mib(d), heat: number(e), watts: number(f), asleep: false };
            else if (kind === "card")
                now[a] = { busy: number(b), used: number(c), size: number(d), heat: scaled(e, 1000), watts: scaled(f, 1e6), asleep: false };
            else if (kind === "heat")
                hot = Math.max(0, scaled(a, 1000));
            else if (kind === "diskheat")
                warm[a] = scaled(b, 1000);
        }
        live = now;
        heat = hot;
        diskHeat = warm;
    }
    function scaled(text: string, by: real): real {
        const n = number(text);
        return n < 0 ? -1 : n / by;
    }
    function mib(text: string): real {
        const n = number(text);
        return n < 0 ? -1 : n * 1048576;
    }

    Process {
        id: still
        command: ["sh", Quickshell.shellPath("services/hardware.sh"), "still"]
        stdout: StdioCollector { onStreamFinished: root.takeStill(text) }
    }
    Process {
        id: moving
        command: ["sh", Quickshell.shellPath("services/hardware.sh"), "live"]
        stdout: StdioCollector { onStreamFinished: if (root.users > 0) root.takeLive(text) }
    }
    Timer {
        interval: root.every
        running: root.users > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: moving.running = true // one at a time: while it runs, this does nothing
    }
}
