import QtQuick
import Quickshell
import qs
import qs.settings

// The grain of the ground, in the themes whose black takes it: a small picture repeated,
// each of its pixels one of the screen's, whatever the scale.
Item {
    id: root

    readonly property real dots: QsWindow.window?.devicePixelRatio ?? 1

    visible: ["dark", "night"].includes(Livery.theme)
    opacity: Spec.grain

    Image {
        width: Math.ceil(root.width * root.dots)
        height: Math.ceil(root.height * root.dots)
        scale: 1 / root.dots
        transformOrigin: Item.TopLeft
        source: "grain-dark.png"
        fillMode: Image.Tile
        horizontalAlignment: Image.AlignLeft
        verticalAlignment: Image.AlignTop
        smooth: false
    }
}
