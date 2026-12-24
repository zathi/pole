import QtQuick
import qs
import qs.kit
import qs.launcher

// The clipboard in tiles: a tile with the field, those of what is listed, and one with
// the keys. The launcher has the first from qs.stage.
Item {
    id: root

    readonly property alias slot: place // of the field
    readonly property alias list: list
    property alias tail: tail.data // after the field
    property alias foot: foot.content
    default property alias tiles: list.tiles
    property alias whole: list.whole

    implicitHeight: head.height + Spec.tileGap + (list.height > 0 ? list.height + Spec.tileGap : 0) + foot.height

    Component.onCompleted: Qt.callLater(() => list.settled = true)

    TileList {
        id: list
        y: head.height + Spec.tileGap
        width: parent.width
    }
    Tile {
        id: head
        width: parent.width
        height: Spec.tileTop

        Icon {
            id: glass
            x: Spec.tileTopPadding
            anchors.verticalCenter: parent.verticalCenter
            name: "search"
            size: Spec.tileTopIcon
            color: Livery.textBody
        }
        Item {
            id: place
            anchors.left: glass.right
            anchors.leftMargin: Spec.tileRowGap
            anchors.right: tail.left
            anchors.rightMargin: Livery.spaceControls
            height: parent.height
        }
        Row {
            id: tail
            anchors.right: parent.right
            anchors.rightMargin: Spec.tileTopPadding
            anchors.verticalCenter: parent.verticalCenter
        }
    }
    Tile {
        id: foot
        y: root.implicitHeight - height
        width: parent.width
        height: Spec.tileFoot
    }
}
