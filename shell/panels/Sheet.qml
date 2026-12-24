import QtQuick
import qs.kit
import qs.kit as Kit

// A column of tiles that slides in from the right edge, all together. There is nothing
// behind them: each tile is its own surface.
Item {
    id: root

    property bool open: true
    property real shown: open ? 1 : 0

    opacity: shown
    visible: shown > 0
    transform: Translate { x: Kit.Spec.panelTravel * (1 - root.shown) }

    Behavior on shown { Morph {} }

    MouseArea { anchors.fill: parent } // a click between two tiles stays on it
}
