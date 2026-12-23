import QtQuick
import qs
import qs.kit
import qs.settings

// The windows of an app over the dock, drawn: the real ones are live.
Rectangle {
    id: root

    property bool on: false
    property real shown: on ? 1 : 0
    Behavior on shown { Morph {} }

    width: row.width + 2 * Spec.glimpsePadding
    height: row.height + 2 * Spec.glimpsePadding
    radius: Livery.radiusControlL
    color: Ink.shell.bgFloat
    border.width: Spec.line
    border.color: Ink.shell.lineDefault
    opacity: shown
    visible: shown > 0

    Row {
        id: row
        x: Spec.glimpsePadding
        y: Spec.glimpsePadding
        spacing: Spec.glimpsePadding

        Repeater {
            model: ["Report, page 1", "Report, page 2"]

            Column {
                id: one
                required property string modelData
                required property int index
                spacing: Livery.spaceChip

                Label {
                    grow: 1
                    width: Spec.glimpseWidth
                    elide: Text.ElideRight
                    type: Livery.typeCaptionPointer
                    color: one.index === 0 ? Ink.shell.textPrimary : Ink.shell.textSecondary
                    text: one.modelData
                }
                Rectangle {
                    width: Spec.glimpseWidth
                    height: Spec.glimpseHeight
                    radius: Livery.radiusControlS
                    color: Ink.shell.bgControl

                    Column {
                        x: Livery.spaceIconLabel
                        y: Livery.spaceIconLabel
                        width: parent.width - 2 * x
                        spacing: Livery.spaceIconLabel

                        Repeater {
                            model: Spec.deskLines
                            Rectangle {
                                required property real modelData
                                width: parent.width * modelData
                                height: Spec.sampleLine
                                radius: height / 2
                                color: Ink.shell.lineDefault
                            }
                        }
                    }
                }
            }
        }
    }
}
