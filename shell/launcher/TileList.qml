import QtQuick
import QtQuick.Effects
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// The tiles of what is listed, which scroll when they are too many. Wider than them, so
// that their shadows are whole beside it.
Item {
    id: root

    default property alias tiles: body.data
    property real whole: 0 // how high they all are
    property real limit: Spec.tilesTall
    readonly property real shown: Math.min(whole, limit) // how high it will be
    readonly property real resting: scroll.running ? scroll.to : list.contentY // where it is scrolled to
    readonly property alias at: list.contentY
    property bool settled: false // it has opened

    signal pointed(real x, real y) // the pointer itself moved, over the tiles

    // each step from where the last one was going
    function reveal(top: real, bottom: real): void {
        const to = Math.max(0, top < resting ? top : Math.max(resting, bottom - shown));
        if (to === resting)
            return;
        scroll.stop();
        scroll.to = to;
        scroll.start();
    }
    function rewind(): void {
        scroll.stop();
        list.contentY = 0;
    }

    height: shown
    Behavior on height {
        enabled: root.settled
        Morph {}
    }

    ScrollArea {
        id: list

        x: -Spec.tileReach
        width: root.width + 2 * Spec.tileReach
        height: root.height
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
        x: list.x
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
}
