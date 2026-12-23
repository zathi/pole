import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.settings

// What comes first, as a list: drag a row by its grip, or stand on the grip and use
// the up and down arrows. moved says the new order; the list shows what it is given.
Item {
    id: root

    property var keys: []
    property int starts: 1 // the number of the first
    property var nameOf: key => key
    property Component trailing // on the right of each row; it is given `key`

    signal moved(var keys, string key)

    property string held // the row in the hand
    property real at: 0 // its top
    readonly property int over: Math.max(0, Math.min(keys.length - 1, Math.round(at / Spec.orderRow)))

    // where a row is while another one goes over it
    function place(key: string): int {
        const i = keys.indexOf(key), from = keys.indexOf(held);
        return held === "" || key === held ? i : from < i && i <= over ? i - 1 : over <= i && i < from ? i + 1 : i;
    }
    function put(key: string, to: int): void {
        if (to < 0 || to >= keys.length || to === keys.indexOf(key))
            return;
        const next = keys.filter(k => k !== key);
        next.splice(to, 0, key);
        moved(next, key);
    }

    width: parent?.width ?? 0
    implicitHeight: keys.length * Spec.orderRow

    Repeater {
        // in one order always, so that a row keeps the keyboard as it moves
        model: ScriptModel { values: [...root.keys].sort() }

        Item {
            id: row

            required property string modelData
            readonly property int index: root.place(modelData)
            readonly property bool held: root.held === modelData

            width: root.width
            height: Spec.orderRow
            y: held ? root.at : index * Spec.orderRow
            z: held ? 1 : 0
            Behavior on y { enabled: !row.held && root.held !== ""; Morph {} }

            Rectangle {
                width: parent.width
                height: Spec.line
                color: Livery.lineSubtle
                visible: !row.held && row.index > 0
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: Spec.bleed
                radius: Livery.radiusControlL
                color: Livery.bgHover
                visible: row.held
            }
            Control {
                id: grip
                x: Livery.spaceControls - (width - Spec.gripIcon) / 2
                anchors.verticalCenter: parent.verticalCenter
                width: Livery.sizeTargetPointer
                height: Livery.sizeTargetPointer
                radius: Livery.radiusControlS
                interactive: false
                activeFocusOnTab: root.keys.length > 1
                visible: root.keys.length > 1
                Accessible.role: Accessible.Button
                Accessible.name: `Move ${root.nameOf(row.modelData)}, ${row.index + root.starts} now`

                Keys.onUpPressed: { Modality.keys = true; root.put(row.modelData, row.index - 1); }
                Keys.onDownPressed: { Modality.keys = true; root.put(row.modelData, row.index + 1); }

                Icon {
                    line: Kit.Spec.glyphLine
                    anchors.centerIn: parent
                    size: Spec.gripIcon
                    name: "grip"
                    color: hand.containsMouse || row.held ? Livery.textPrimary : Livery.textTertiary
                }
                MouseArea {
                    id: hand

                    property real from

                    anchors.fill: parent
                    hoverEnabled: true
                    preventStealing: true
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    onPressed: event => {
                        Modality.keys = false;
                        grip.forceActiveFocus(Qt.MouseFocusReason);
                        from = mapToItem(root, 0, event.y).y - row.y;
                        root.at = row.y;
                        root.held = row.modelData;
                    }
                    onPositionChanged: event => {
                        if (pressed)
                            root.at = Math.max(0, Math.min(root.height - row.height, mapToItem(root, 0, event.y).y - from));
                    }
                    onReleased: {
                        const to = root.over;
                        root.held = "";
                        root.put(row.modelData, to);
                    }
                    onCanceled: root.held = ""
                }
            }
            Label {
                id: number
                x: Livery.spaceControls + Spec.gripIcon + Spec.menuRow
                width: Spec.orderNumber
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Livery.textTertiary
                text: (row.held ? root.over : row.index) + root.starts
            }
            Label {
                anchors.left: number.right
                anchors.leftMargin: Spec.menuRow
                anchors.right: tail.left
                anchors.rightMargin: Livery.spaceControls
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                font.weight: Livery.typeTitlePointer.weight
                text: root.nameOf(row.modelData)
            }
            Loader {
                id: tail

                readonly property string key: row.modelData

                anchors.right: parent.right
                anchors.rightMargin: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                sourceComponent: root.trailing
                onLoaded: item.key = key
            }
        }
    }
}
