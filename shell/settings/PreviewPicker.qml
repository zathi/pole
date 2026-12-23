import QtQuick
import qs
import qs.kit
import qs.settings

// Where the preview of a page goes, drawn. It is about this window alone, so it changes
// at once, with nothing to save.
Card {
    id: root

    at: "top"
    label: "Where the preview goes"
    aside: "In this window, at once"

    Item {
        width: parent?.width ?? 0
        height: picker.height + Spec.margin

        Picker {
            id: picker
            x: Spec.margin
            width: parent.width - 2 * x
            name: "settingsPreview"
            direct: true
            inside: true
            tall: Spec.placeTall
            model: [{ value: "top", title: "On top" }, { value: "side", title: "On the side" }]

            picture: Item {
                id: small

                property var entry: ({ value: "" })
                readonly property bool side: entry.value === "side"
                readonly property real menu: width * Spec.placeMenu
                readonly property real start: Livery.spaceIconLabel + menu + Spec.placeGap // of the page
                readonly property real page: width - start - Livery.spaceIconLabel

                component Part: Rectangle {
                    y: Livery.spaceIconLabel
                    height: small.height - y - Livery.spaceIconLabel
                    radius: Livery.radiusKey
                    color: root.look.bgGroup
                }

                Rectangle {
                    anchors.fill: parent
                    color: root.look.bgPanel
                }
                Part {
                    x: Livery.spaceIconLabel
                    width: small.menu
                }
                Part {
                    id: preview
                    x: small.start
                    width: small.side ? (small.page - Spec.placeGap) * Spec.placePart : small.page
                    height: small.side ? small.height - 2 * y : Spec.placeStage
                    color: root.look.textTertiary
                }
                Repeater {
                    model: 2

                    Part {
                        required property int index
                        readonly property real half: small.side ? (small.height - 2 * Livery.spaceIconLabel - Spec.placeGap) / 2 : (small.page - Spec.placeGap) / 2
                        x: small.side ? preview.x + preview.width + Spec.placeGap : small.start + index * (half + Spec.placeGap)
                        y: small.side ? Livery.spaceIconLabel + index * (half + Spec.placeGap) : preview.y + preview.height + Spec.placeGap
                        width: small.side ? small.page - preview.width - Spec.placeGap : half
                        height: small.side ? half : small.height - y - Livery.spaceIconLabel
                    }
                }
            }
        }
    }
}
