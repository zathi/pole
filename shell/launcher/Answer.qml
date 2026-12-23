import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher
import "calc.js" as Calc

// The calculator's answer, on every key. It rests in smoke until the sum is whole.
Item {
    id: root

    property string sum
    readonly property var result: Calc.solve(sum, Sums.ans)
    readonly property bool failed: result.error !== undefined
    readonly property bool ready: !failed && !result.empty && result.whole
    readonly property string text: failed || result.empty ? "" : Calc.write(result.value) + (result.unit ? " " + result.unit : "")
    readonly property string bare: ready ? Calc.bare(result.value) : ""

    implicitHeight: column.implicitHeight + 2 * Livery.spacePanel

    Column {
        id: column
        x: Kit.Spec.menuItemPadding
        y: Livery.spacePanel
        width: parent.width - 2 * x
        spacing: Livery.spaceControls

        Chip {
            text: `ans = ${Calc.write(Sums.ans ?? 0)}`
            visible: Sums.ans !== null && /ans/i.test(root.sum)
        }
        Label {
            width: parent.width
            type: Livery.typeDisplayMPointer
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: Livery.typeSectionPointer.size
            color: root.ready ? Livery.textPrimary : Livery.textTertiary
            text: root.text
            visible: text !== ""
        }
        Label {
            type: Livery.typeBodyTouch
            color: Livery.textBody
            text: root.result.error ?? ""
            visible: root.failed
        }
        Row {
            visible: root.failed

            Repeater {
                model: root.failed ? [root.sum.slice(0, root.result.from), root.sum.slice(root.result.from, root.result.to), root.sum.slice(root.result.to)] : []

                Label {
                    id: part

                    required property string modelData
                    required property int index

                    type: Livery.typeLabelPointer
                    font.pixelSize: Kit.Spec.monoField * grow
                    font.letterSpacing: 0
                    color: index === 1 ? Livery.textPrimary : Livery.textTertiary
                    text: modelData

                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: Kit.Spec.focusLine
                        color: Livery.signalSelect
                        visible: part.index === 1
                    }
                }
            }
        }
        Label {
            type: Livery.typeCaptionPointer
            color: Livery.textTertiary
            text: "A sum, or units: 10 km in mi"
            visible: root.result.empty ?? false
        }
    }
}
