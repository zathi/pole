import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.services
import qs.settings

// What this computer is, the systems it can still start, and what it is made of.
Cards {
    id: root

    readonly property var facts: [["Host", Quickshell.env("HOSTNAME") || host.text().trim()], ["Up for", Computer.uptime], ["System", Computer.facts.os],
        ["Compositor", Computer.facts.niri]].filter(f => f[1])

    // { title, text, part, value }: part is how full or how busy, or -1 where that has no measure
    readonly property var parts: {
        const cpu = Hardware.cpu, memory = Hardware.memory, all = [];
        const say = list => list.filter(t => t).join(", ");
        const add = (title, text, part, value) => all.push({ title, text, part, value });
        if (cpu.name)
            add("Processor", say([cpu.name, cpu.cores > 1 ? `${cpu.cores} cores${cpu.ghz > 0 ? ` at ${cpu.ghz.toFixed(1)} GHz` : ""}` : ""]),
                Computer.busy, `${Math.round(100 * Computer.busy)}%`);
        for (const card of Hardware.cards) {
            const now = Hardware.live[card.id];
            add("Graphics", say([card.name, card.driver ? `driver ${card.driver}` : ""]), now?.busy >= 0 ? now.busy / 100 : -1,
                now?.asleep ? "Asleep" : now?.busy >= 0 ? `${Math.round(now.busy)}%` : "");
            if (now?.size > 0)
                add("Graphics memory", Hardware.cards.length > 1 ? `On the ${card.name}` : "On the graphics card", Math.max(0, now.used) / now.size, Computer.part(now.used, now.size));
        }
        if (Computer.memoryText)
            add("Memory", memory.kind ? `${memory.kind}${memory.speed > 0 ? ` at ${memory.speed} MT/s` : ""}` : "", Computer.memory, Computer.memoryText);
        // the one the system is on, then the others, but for what is plugged in and out
        const own = Hardware.disks.find(d => d.id === Hardware.home);
        if (Computer.diskText)
            add("Disk", own ? `${own.kind}, ${Computer.sold(own.size)}` : "", Computer.disk, Computer.diskText);
        for (const disk of Hardware.disks.filter(d => d !== own && !d.usb))
            add(own ? "Another disk" : "Disk", disk.name, -1, `${disk.kind}, ${Computer.sold(disk.size)}`);
        if (Hardware.board.name)
            add("Motherboard", Hardware.board.name, -1, Hardware.board.bios ? `BIOS ${Hardware.board.bios.split(",")[0]}` : "");
        const screens = Quickshell.screens;
        if (screens.length > 0)
            add("Screens", screens.map(s => s.model || s.name).join(", "), -1, String(screens.length));
        return all;
    }
    readonly property var made: Computer.generations

    Component.onCompleted: {
        Computer.refresh();
        Computer.users++;
        Hardware.users++;
    }
    Component.onDestruction: {
        Computer.users--;
        Hardware.users--;
    }

    FileView {
        id: host
        path: "/proc/sys/kernel/hostname"
        blockLoading: true
        printErrors: false
    }

    component Value: Label {
        type: Livery.typeLabelPointer
        font.pixelSize: Livery.typeBodyPointer.size * grow
        font.letterSpacing: 0
        color: look.textBody
    }

    PreviewPicker {}
    Carry { at: "right" }
    Card {
        at: "left"
        label: "This computer"
        visible: root.facts.length > 0

        Repeater {
            model: root.facts.length
            visible: false // the card counts its visible rows

            Fact {
                required property int index
                title: root.facts[index]?.[0] ?? ""
                value: root.facts[index]?.[1] ?? ""
            }
        }
    }
    Card {
        at: "bottom"
        label: "Hardware"
        aside: "Model and use, live"
        visible: root.parts.length > 0

        Repeater {
            model: root.parts.length
            visible: false // the card counts its visible rows

            SettingRow {
                id: row

                required property int index
                readonly property var is: root.parts[index] ?? { title: "", text: "", part: -1, value: "" }
                title: is.title
                text: is.text

                Row {
                    spacing: Livery.spaceControls
                    visible: row.is.value !== ""

                    Sectors {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Spec.meterWidth
                        value: Math.max(0, row.is.part)
                        visible: row.is.part >= 0
                    }
                    Value {
                        width: row.is.part >= 0 ? Math.max(implicitWidth, Spec.valueWidth) : implicitWidth
                        horizontalAlignment: Text.AlignRight
                        text: row.is.value
                    }
                }
            }
        }
    }
    Card {
        at: "bottom"
        label: "NixOS generations"
        visible: root.made.length > 0

        Repeater {
            model: root.made
            visible: false // the group counts its visible rows

            SettingRow {
                id: generation

                required property var modelData
                title: modelData.number
                text: `${modelData.date} · ${modelData.version}`

                Status {
                    visible: generation.modelData.now || generation.modelData.booted
                    flag: generation.modelData.now ? look.signalOk : look.textTertiary
                    text: generation.modelData.now ? "In use" : "Started with"
                }
            }
        }
        SettingRow {
            title: "Start an older one"
            text: "Restart, and pick it in the menu before the system starts"
            visible: root.made.length > 1
        }
    }
}
