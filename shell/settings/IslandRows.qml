import QtQuick
import Quickshell
import qs
import qs.kit
import qs.config
import qs.settings

// How the island sits, what comes on it and in which order, and the screens it rests on.
Cards {
    id: root

    readonly property var kinds: ({
        level: "Volume and brightness",
        notification: "Notifications",
        charging: "Charging",
        finished: "Something finished",
        break: "Break reminder"
    })
    readonly property var known: Config.all.momentOrder.is
    readonly property var order: {
        const mine = Draft.base.momentOrder.filter((k, i, all) => known.includes(k) && all.indexOf(k) === i);
        return [...mine, ...known.filter(k => !mine.includes(k))];
    }

    function put(kind: string, on: bool): void {
        Draft.put({ momentsOff: known.filter(k => k === kind ? !on : Draft.base.momentsOff.includes(k)) });
        Draft.show("momentsOff", kind);
    }

    ShapePicker {}
    Card {
        at: "right"
        label: "What comes first"
        aside: "Drag to reorder"

        // a flat battery, a full disk, and who watches the screen
        Item {
            width: parent?.width ?? 0
            height: Spec.orderRow

            component Small: Label {
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Livery.textTertiary
            }
            Small {
                id: first
                x: Livery.spaceControls + Spec.gripIcon + Spec.menuRow
                width: Spec.orderNumber
                text: "1"
            }
            Label {
                anchors.left: first.right
                anchors.leftMargin: Spec.menuRow
                anchors.verticalCenter: parent.verticalCenter
                font.weight: Livery.typeTitlePointer.weight
                text: "Critical and recording"
            }
            Small {
                anchors.right: parent.right
                anchors.rightMargin: Livery.spacePanel
                text: "Always first"
            }
        }
        Order {
            keys: root.order
            starts: 2
            nameOf: kind => root.kinds[kind]
            onMoved: (keys, kind) => {
                Draft.put({ momentOrder: keys });
                Draft.show("momentOrder", kind);
            }
            trailing: Toggle {
                property string key: "level"
                on: !Draft.base.momentsOff.includes(key)
                Accessible.name: root.kinds[key]
                onToggled: on => root.put(key, on)
            }
        }
    }
    Parts {
        at: "right"
        name: "islandOff"
        label: "Screens"
        aside: "Off, only what you open and what is critical"
        parts: Quickshell.screens.map(s => [s.name, s.name])
    }
}
