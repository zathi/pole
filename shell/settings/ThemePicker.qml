import QtQuick
import qs
import qs.config
import qs.kit
import qs.settings

// The themes from close by: the ground of each, a sheet on it, and its letters.
Picker {
    name: "theme"
    tall: Spec.thumbTheme
    across: width < Spec.twoColumns ? 3 : model.length
    model: [["dark", "Matte and dark"], ["light", "Paper"], ["night", "Warm, for late"], ["oled", "True black"], ["high-contrast", "Clear lines"]]
        .map(([value, text]) => ({ value, title: Pages.shown("theme", value), text }))

    picture: Rectangle {
        id: one

        property var entry: ({ value: "dark" })
        readonly property var ink: Livery.palettes[entry.value]
        readonly property bool lined: entry.value === "high-contrast"
        color: ink["bg.ground"]

        // its line shows at the top and the left; the rest runs off the picture
        Rectangle {
            x: Spec.themeSheetIn
            y: Spec.themeSheetIn
            width: parent.width - x + Spec.line
            height: parent.height - y + Spec.line
            topLeftRadius: Livery.radiusControl
            color: one.ink[["light", "oled"].includes(one.entry.value) ? "bg.float" : "bg.control"]
            border.width: one.lined ? Spec.line : 0
            border.color: one.ink["line.default"]

            Column {
                x: Spec.themeSheetX
                y: Spec.themeSheetY
                width: parent.width - 2 * x
                spacing: Spec.themeLinesGap

                Label {
                    grow: 1
                    type: Object.assign({}, Livery.typeDisplaySPointer, { size: Spec.themeLetters, tracking: Spec.themeLettersTracking })
                    lineHeight: Spec.themeLettersLine
                    color: one.ink["text.primary"]
                    text: "Aa"
                }
                Repeater {
                    model: Spec.themeLines

                    Rectangle {
                        required property real modelData
                        width: parent.width * modelData
                        height: Spec.themeLine
                        radius: height / 2
                        color: one.ink["text.secondary"]
                    }
                }
            }
        }
    }
}
