import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The speakers or the microphones of a card. The arrows move, and pick.
Roving {
    id: root

    property var nodes: []
    property var used: null
    property string icon

    readonly property int across: Math.min(2, Math.max(1, count))

    signal chosen(var node)

    function choose(i: int): void {
        index = i;
        if (nodes[i] !== used)
            chosen(nodes[i]);
    }

    width: parent?.width ?? 0
    implicitHeight: grid.height + Livery.spaceControls
    count: nodes.length
    vertical: true
    ticks: true
    onMoved: i => choose(i)
    onTicked: i => choose(i)

    Grid {
        id: grid
        x: Livery.spaceControls
        width: parent.width - 2 * x
        columns: root.across
        spacing: Spec.margin

        Repeater {
            model: root.nodes

            Tile {
                required property int index
                required property var modelData

                width: (grid.width - (root.across - 1) * grid.spacing) / root.across
                icon: root.icon
                title: Audio.nameOf(modelData)
                used: modelData === root.used
                focusItem: root
                focused: root.ringed && index === root.index
                onClicked: root.choose(index)
            }
        }
    }
}
