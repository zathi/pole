import QtQuick
import qs
import qs.settings

// How the island sits, drawn on your wallpaper. Auto shows both of its ways.
Picker {
    id: root

    name: "islandShape"
    model: [
        { value: "auto", title: "Auto", text: "Floats, hangs over a window", ways: [{ hangs: false, window: false }, { hangs: true, window: true }] },
        { value: "island", title: "Island", text: "Always floats", ways: [{ hangs: false, window: true }] },
        { value: "notch", title: "Notch", text: "Always hangs from the top", ways: [{ hangs: true, window: true }] }
    ]

    picture: Row {
        id: one

        property var entry: ({ ways: [] })
        spacing: Spec.pickLine

        Repeater {
            model: one.entry.ways

            Item {
                id: way

                required property var modelData
                width: (one.width - (one.entry.ways.length - 1) * one.spacing) / one.entry.ways.length
                height: one.height
                clip: true

                Backdrop {}
                Rectangle {
                    id: island
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: way.modelData.hangs ? 0 : Spec.shapeIslandTop
                    width: Spec.shapeIslandWidth
                    height: Spec.shapeIslandHeight
                    radius: height / 2
                    topLeftRadius: way.modelData.hangs ? 0 : radius
                    topRightRadius: topLeftRadius
                    color: Ink.shell.bgFloat
                }
                Rectangle {
                    x: Spec.shapeWindowIn
                    y: island.y + island.height + Spec.shapeWindowGap
                    width: parent.width - 2 * x
                    height: parent.height - y
                    topLeftRadius: Livery.radiusKey
                    topRightRadius: Livery.radiusKey
                    color: Ink.shell.bgPanel
                    visible: way.modelData.window
                }
            }
        }
    }
}
