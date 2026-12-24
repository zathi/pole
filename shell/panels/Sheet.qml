import QtQuick
import qs.kit
import qs.kit as Kit

// A column of tiles that slides in from the edge it belongs to, all together. There is
// nothing behind them: each tile is its own surface.
Item {
    id: root

    property bool open: true
    property int edge: Qt.RightEdge
    property real shown: open ? 1 : 0
    readonly property real travel: Kit.Spec.panelTravel * (1 - shown)

    opacity: shown
    visible: shown > 0
    transform: Translate {
        x: root.edge === Qt.RightEdge ? root.travel : root.edge === Qt.LeftEdge ? -root.travel : 0
        y: root.edge === Qt.BottomEdge ? root.travel : root.edge === Qt.TopEdge ? -root.travel : 0
    }

    Behavior on shown { Morph {} }

    MouseArea { anchors.fill: parent } // a click between two tiles stays on it
}
