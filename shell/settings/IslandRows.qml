import QtQuick
import Quickshell
import qs
import qs.kit
import qs.config
import qs.settings

// What comes on the island and in which order, and the screens it rests on.
Column {
    id: root

    readonly property var kinds: ({
        level: ["Volume and brightness", "When a key or another app changes them"],
        notification: ["Notifications", "Off, they go straight to the list"],
        charging: ["Charging", "When the charger is plugged in"],
        finished: ["Something finished", "A download, a screenshot, a recording"],
        break: ["Break reminder", "How often is set above"]
    })
    readonly property var known: Config.all.momentOrder.is
    readonly property var order: {
        const mine = Draft.base.momentOrder.filter((k, i, all) => known.includes(k) && all.indexOf(k) === i);
        return [...mine, ...known.filter(k => !mine.includes(k))];
    }

    function earlier(kind: string): void {
        const next = order.filter(k => k !== kind);
        next.splice(order.indexOf(kind) - 1, 0, kind);
        Draft.put({ momentOrder: next });
        Draft.show("momentOrder", kind);
    }
    function put(kind: string, on: bool): void {
        Draft.put({ momentsOff: known.filter(k => k === kind ? !on : Draft.base.momentsOff.includes(k)) });
        Draft.show("momentsOff", kind);
    }

    spacing: Spec.gap

    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "What comes first" }
        Group {
            width: parent.width

            SettingRow {
                title: "Critical, then recording"
                text: "Always first: a flat battery, a full disk, and who watches the screen"
            }
            Repeater {
                model: ScriptModel { values: root.order }
                visible: false // the group counts its visible rows

                SettingRow {
                    id: row

                    required property string modelData
                    readonly property bool on: !Draft.base.momentsOff.includes(modelData)

                    title: root.kinds[modelData][0]
                    text: root.kinds[modelData][1]
                    changed: !on || root.order.indexOf(modelData) !== root.known.indexOf(modelData)

                    Row {
                        spacing: Livery.spaceControls

                        Button {
                            anchors.verticalCenter: parent.verticalCenter
                            size: Livery.sizeHeightDense
                            kind: "ghost"
                            text: "Earlier"
                            visible: root.order[0] !== row.modelData
                            onClicked: root.earlier(row.modelData)
                        }
                        Toggle {
                            anchors.verticalCenter: parent.verticalCenter
                            on: row.on
                            Accessible.name: row.title
                            onToggled: on => root.put(row.modelData, on)
                        }
                    }
                }
            }
        }
    }
    Parts {
        width: parent.width
        name: "islandOff"
        label: "Screens"
        parts: Quickshell.screens.map(s => [s.name, s.name, "Off, it comes only for what you open there and what is critical"])
    }
}
