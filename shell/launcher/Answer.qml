import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher
import "calc.js" as Calc

// The calculator's answer, on every key. It rests in smoke until the sum is whole.
Item {
    id: root

    required property Solution solution
    property bool large: false // a tile of its own, with what was asked above

    implicitHeight: column.implicitHeight + (large ? Spec.tileSumTop + Livery.spaceGroup : 2 * Livery.spacePanel)

    Column {
        id: column
        x: root.large ? Livery.spaceGroup : Kit.Spec.menuItemPadding
        y: root.large ? Spec.tileSumTop : Livery.spacePanel
        width: parent.width - 2 * x
        spacing: root.large ? Livery.spaceIconLabel : Livery.spaceControls

        Chip {
            text: `ans = ${Calc.write(Sums.ans ?? 0)}`
            visible: Sums.ans !== null && /ans/i.test(root.solution.sum)
        }
        Label {
            width: parent.width
            type: Livery.typeSectionPointer
            font.weight: Livery.typeBodyPointer.weight
            elide: Text.ElideLeft
            color: Livery.textSecondary
            text: root.solution.result.empty ? hint.text : root.solution.sum
            visible: root.large && !root.solution.failed
        }
        Label {
            width: parent.width
            type: root.large ? Livery.typeDisplayLPointer : Livery.typeDisplayMPointer
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: Livery.typeSectionPointer.size
            color: root.solution.ready ? Livery.textPrimary : Livery.textTertiary
            text: root.large && !root.solution.ready && !root.solution.failed ? "…" : root.solution.text
            visible: text !== ""
        }
        Label {
            type: Livery.typeBodyTouch
            color: Livery.textBody
            text: root.solution.result.error ?? ""
            visible: root.solution.failed
        }
        Row {
            visible: root.solution.failed

            Repeater {
                model: root.solution.failed ? [root.solution.sum.slice(0, root.solution.result.from), root.solution.sum.slice(root.solution.result.from, root.solution.result.to), root.solution.sum.slice(root.solution.result.to)] : []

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
            id: hint
            type: Livery.typeCaptionPointer
            color: Livery.textTertiary
            text: "A sum, or units: 10 km in mi"
            visible: !root.large && (root.solution.result.empty ?? false)
        }
    }
}
