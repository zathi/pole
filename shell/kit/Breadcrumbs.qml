import QtQuick
import Quickshell
import qs

// The way back up. Past four levels the middle folds into …, which opens a menu.
// The last one is where you are, not a link.
Row {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property var model: []

    readonly property bool folds: model.length > Spec.crumbMax
    readonly property var folded: folds ? model.slice(1, -2) : []
    // indexes to draw; -1 is the fold
    readonly property var shown: folds ? [0, -1, model.length - 2, model.length - 1] : model.map((_, i) => i)

    signal chosen(int index)

    spacing: Spec.crumbGap

    Repeater {
        model: root.shown

        Row {
            id: step

            required property int index
            required property int modelData
            readonly property bool here: modelData === root.model.length - 1

            spacing: Spec.crumbGap

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "next"
                size: Spec.iconSmall
                line: Spec.glyphLine
                color: root.look.textDisabled
                visible: step.index > 0
            }
            Link {
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeBodyPointer
                ink: root.look.textTertiary
                underlined: false
                text: root.model[step.modelData] ?? ""
                visible: step.modelData >= 0 && !step.here
                onClicked: root.chosen(step.modelData)
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: root.model[step.modelData] ?? ""
                visible: step.here
            }
            Control {
                id: fold
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: dots.implicitWidth + 2 * Spec.keyPadding
                implicitHeight: Livery.sizeHeightKey
                radius: Livery.radiusKey
                visible: step.modelData < 0
                Accessible.name: "folded levels"
                onClicked: hidden.open()

                Rectangle {
                    anchors.fill: parent
                    radius: fold.radius
                    color: hidden.opened ? root.look.bgHover : fold.surface(root.look.bgControl)
                }
                Label {
                    id: dots
                    anchors.centerIn: parent
                    color: root.look.textBody
                    text: "…"
                }
                Menu {
                    id: hidden
                    model: root.folded
                    onChosen: i => root.chosen(i + 1)
                }
            }
        }
    }
}
