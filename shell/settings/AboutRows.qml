import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.settings

// What this computer is, how full it is, and the systems it can still start.
Column {
    id: root

    property string query
    readonly property var facts: [["host", Quickshell.env("HOSTNAME") || host.text().trim()], ["up for", Computer.uptime], ["system", Computer.facts.os],
        ["kernel", Computer.facts.kernel], ["compositor", Computer.facts.niri], ["processor", Computer.facts.cpu],
        ["screens", Computer.screens]].filter(f => f[1] && (query === "" || Pages.has(f.join(" "), query)))
    readonly property var meters: [["processor", Computer.busy, `${Math.round(100 * Computer.busy)}%`],
        ["memory", Computer.memory, Computer.memoryText], ["disk", Computer.disk, Computer.diskText]]
        .filter(m => m[2] && (query === "" || Pages.has(m[0] + " in use", query)))
    readonly property var made: Computer.generations.filter(g => query === "" || Pages.has(`generation ${g.number} ${g.version}`, query))
    readonly property bool any: facts.length + meters.length + made.length > 0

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

    Column {
        width: parent.width
        spacing: Spec.labelGap
        visible: root.facts.length > 0

        SmallLabel { text: "this computer" }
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

        SmallLabel { text: "in use" }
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

        SmallLabel { text: "nixos generations" }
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
                        text: generation.modelData.now ? "in use" : "started with"
                    }
                }
            }
            SettingRow {
                title: "start an older one"
                text: "restart, and pick it in the menu before the system starts"
                visible: root.query === "" && root.made.length > 1
            }
        }
    }
}
