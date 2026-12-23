import QtQuick
import qs
import qs.config
import qs.settings

// The themes, each on your wallpaper: its island, and a window that wears it.
Picker {
    name: "theme"
    tall: Spec.thumbTheme
    across: width < Spec.twoColumns ? 3 : model.length
    model: ["dark", "light", "night", "oled", "high-contrast"].map(value => ({ value, title: Pages.shown("theme", value) }))

    picture: Item {
        id: one

        property var entry: ({ value: "dark" })
        readonly property var ink: Livery.palettes[entry.value]

        Backdrop {}
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Spec.themeIslandTop
            width: Spec.themeIslandWidth
            height: Spec.themeIslandHeight
            radius: height / 2
            color: one.ink["bg.float"]
        }
        Rectangle {
            x: Spec.themeWindowIn
            y: Spec.themeWindowTop
            width: parent.width - 2 * x
            height: parent.height - y
            topLeftRadius: Livery.radiusControlS
            topRightRadius: Livery.radiusControlS
            color: one.ink["bg.panel"]

            Column {
                x: Livery.spaceControls
                y: Livery.spaceControls
                width: parent.width - 2 * x
                spacing: Spec.shapeWindowGap

                component Line: Rectangle {
                    property real part
                    width: parent.width * part
                    height: Spec.themeLine
                    radius: height / 2
                    color: one.ink["text.disabled"]
                }
                Line { part: 0.54; height: Spec.sampleLine; color: one.ink["text.primary"] }
                Line { part: 0.86 }
                Line { part: 0.7 }
                Rectangle {
                    width: Spec.themeButtonWidth
                    height: Spec.themeButtonHeight
                    radius: Livery.spaceChip
                    color: one.ink["button.primary.bg"]
                }
            }
        }
    }
}
