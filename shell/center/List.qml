import QtQuick
import qs
import qs.kit
import qs.center

// The rows of an open list, one under the other, or a line that says why there is none.
Item {
    id: root

    property string empty // shown in the place of the rows, or ""
    property string action
    property bool looking: false // for more
    default property alias rows: column.data

    signal acted

    EmptyState {
        anchors.centerIn: parent
        text: root.empty
        action: root.action
        visible: root.empty !== ""
        onActed: root.acted()
    }
    ScrollArea {
        id: scroll
        anchors.fill: parent
        contentHeight: column.height
        clip: interactive
        visible: root.empty === ""

        Column {
            id: column
            width: parent.width
            spacing: Spec.partGap

            function reached(row: Item): void {
                scroll.show(row);
            }
        }
    }
    Loading {
        anchors.right: parent.right
        anchors.rightMargin: Spec.partClose + Livery.spaceGroup
        y: -Spec.partTop - (Spec.partHead + height) / 2
        visible: root.looking
    }
}
