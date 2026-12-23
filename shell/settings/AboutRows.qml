import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.settings

// What this computer is, how full it is, and the systems it can still start.
Column {
    id: root

    readonly property var facts: [["Host", Quickshell.env("HOSTNAME") || host.text().trim()], ["Up for", Computer.uptime], ["System", Computer.facts.os],
        ["Kernel", Computer.facts.kernel], ["Compositor", Computer.facts.niri], ["Processor", Computer.facts.cpu],
        ["Screens", Computer.screens]].filter(f => f[1])
    readonly property var meters: [["Processor", Computer.busy, `${Math.round(100 * Computer.busy)}%`],
        ["Memory", Computer.memory, Computer.memoryText], ["Disk", Computer.disk, Computer.diskText]]
        .filter(m => m[2])
    readonly property var made: Computer.generations

    spacing: Spec.gap
    Component.onCompleted: {
        Computer.refresh();
        Computer.users++;
    }
    Component.onDestruction: Computer.users--

    FileView {
        id: host
        path: "/proc/sys/kernel/hostname"
        blockLoading: true
        printErrors: false
    }

    component Value: Label {
        type: Livery.typeLabelPointer
        font.letterSpacing: 0
        color: look.textBody
    }

    Carry { width: parent.width }
    Column {
        width: parent.width
        spacing: Spec.labelGap
        visible: root.facts.length > 0

        SmallLabel { text: "This computer" }
        Group {
            width: parent.width

            Repeater {
                model: root.facts.length
                visible: false // the group counts its visible rows

                SettingRow {
                    id: fact

                    required property int index
                    title: root.facts[index]?.[0] ?? ""

                    Value { text: root.facts[fact.index]?.[1] ?? "" }
                }
            }
        }
    }
    Column {
        width: parent.width
        spacing: Spec.labelGap
        visible: root.meters.length > 0

        SmallLabel { text: "In use" }
        Group {
            width: parent.width

            Repeater {
                model: root.meters.length
                visible: false // the group counts its visible rows

                SettingRow {
                    id: meter

                    required property int index
                    readonly property var is: root.meters[index] ?? ["", 0, ""]
                    title: is[0]

                    Row {
                        spacing: Livery.spaceControls

                        Sectors {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Spec.meterWidth
                            value: meter.is[1]
                        }
                        Value {
                            width: Spec.valueWidth
                            horizontalAlignment: Text.AlignRight
                            text: meter.is[2]
                        }
                    }
                }
            }
        }
    }
    Column {
        width: parent.width
        spacing: Spec.labelGap
        visible: root.made.length > 0

        SmallLabel { text: "NixOS generations" }
        Group {
            width: parent.width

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
}
