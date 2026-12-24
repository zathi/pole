import QtQuick
import QtQuick.Effects
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// What the launcher and the clipboard in tiles share: a tile with the field, the tiles
// of what is listed, and a tile with the keys.
Item {
    id: root

    property bool low: false // the field and the keys under the list
    readonly property alias slot: place // of the field
    readonly property alias body: body
    readonly property alias list: list
    readonly property real resting: scroll.running ? scroll.to : list.contentY // where it is scrolled to
    property alias tail: tail.data // after the field
    property alias foot: foot.content
    default property alias tiles: body.data
    property real whole: 0 // how high what is listed is
    property bool settled: false // it has opened

    signal pointed(real x, real y) // the pointer itself moved, over the body

    // each step from where the last one was going
    function reveal(top: real, bottom: real): void {
        const from = scroll.running ? scroll.to : list.contentY;
        const to = Math.max(0, top < from ? top : Math.max(from, bottom - list.shown));
        if (to === from)
            return;
        scroll.stop();
        scroll.to = to;
        scroll.start();
    }

    implicitHeight: head.height + Spec.tileGap + (list.height > 0 ? list.height + Spec.tileGap : 0) + foot.height

    Component.onCompleted: Qt.callLater(() => settled = true)

    ScrollArea {
        id: list

        readonly property real shown: Math.min(contentHeight, Spec.tilesTall)

        // wider than the tiles, so that their shadows are whole beside it
        x: -Spec.tileReach
        y: root.low ? 0 : head.height + Spec.tileGap
        width: root.width + 2 * Spec.tileReach
        height: shown
        contentHeight: root.whole
        clip: contentHeight > height
        // what is cut has the corners of a tile, and no shadow beside it
        layer.enabled: clip
        layer.smooth: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: corners
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }
        onMovementStarted: scroll.stop()

        Behavior on height {
            enabled: root.settled && !root.low
            Morph {}
        }
        Glide {
            id: scroll
            target: list
            property: "contentY"
        }
        // not when the list moves under the pointer, nor where it already was when this
        // opened
        HoverHandler {
            property point last: Qt.point(-1, -1)
            target: null
            onPointChanged: {
                const now = point.scenePosition;
                const moved = last.x >= 0 && (now.x !== last.x || now.y !== last.y);
                last = Qt.point(now.x, now.y);
                if (!hovered || !moved)
                    return;
                const p = body.mapFromItem(null, now.x, now.y);
                root.pointed(p.x, p.y);
            }
        }

        Item {
            id: body
            x: Spec.tileReach
            width: root.width
            height: root.whole
        }
    }

    Item {
        id: corners
        width: list.width
        height: list.height
        visible: false
        layer.enabled: list.clip

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: Spec.tileReach - Kit.Spec.line
            anchors.rightMargin: anchors.leftMargin
            radius: Livery.radiusCard
        }
    }

    Tile {
        id: head
        y: root.low ? (list.height > 0 ? list.height + Spec.tileGap : 0) : 0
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
