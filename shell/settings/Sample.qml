import QtQuick
import qs
import qs.kit
import qs.settings

// A small window in a theme, whatever the surface around it wears.
Rectangle {
    id: root

    required property var ink // livery's tokens in that theme
    property string text
    property var lines: Spec.sampleLines
    property bool buttons: true
    property bool upright: false // tall: its name very large, its buttons at the bottom

    height: Spec.sampleHeight
    radius: Livery.radiusControlL
    color: ink["bg.ground"]
    border.width: Spec.line
    border.color: ink["line.default"]
    Accessible.role: Accessible.StaticText
    Accessible.name: `A window in ${text}`

    Column {
        x: Livery.spacePanel
        y: Livery.spacePanel
        width: parent.width - 2 * x
        spacing: Spec.menuRow

        Label {
            grow: Draft.view.textSize / 100 // before it is saved
            type: root.upright ? Livery.typeDisplayMPointer : Livery.typeTitlePointer
            width: parent.width
            elide: Text.ElideRight
            color: root.ink["text.primary"]
            text: root.text
            visible: text !== ""
        }
        Repeater {
            model: root.lines

            Rectangle {
                required property int index
                required property real modelData
                width: parent.width * modelData
                height: Spec.sampleLine
                radius: height / 2
                color: root.ink[index === 0 && root.text === "" ? "text.primary" : "text.disabled"]
            }
        }
        Row {
            topPadding: root.upright ? parent.parent.height - 2 * parent.y - Livery.sizeHeightDense - y : Spec.point
            spacing: Livery.spaceIconLabel
            visible: root.buttons

            component Press: Rectangle {
                property alias words: words.text
                property bool primary: false

                width: words.width + 2 * Spec.tabPadding
                height: Livery.sizeHeightDense
                radius: Livery.radiusControl
                color: root.ink[primary ? "button.primary.bg" : "bg.hover"]

                Label {
                    grow: Draft.view.textSize / 100 // before it is saved
                    id: words
                    anchors.centerIn: parent
                    type: Livery.typeCaptionPointer
                    font.weight: Livery.typeTitlePointer.weight
                    color: root.ink[parent.primary ? "button.primary.text" : "text.primary"]
                }
            }
            Press { primary: true; words: "Open" }
            Press { words: "Later" }
        }
    }
}
