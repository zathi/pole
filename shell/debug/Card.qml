import QtQuick
import qs
import qs.kit

// One service: whether it is there, what it says, and its controls.
Column {
    id: root

    property string name
    property bool available
    property string why
    property var facts: [] // [name, value] pairs
    default property alias controls: extra.data

    spacing: Livery.spaceControls

    Item {
        width: root.width
        height: heading.implicitHeight

        Label {
            id: heading
            type: Livery.typeSectionPointer
            text: root.name
        }
        Status {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            flag: root.available ? Livery.signalOk : Livery.textTertiary
            text: root.available ? "Available" : "Not available"
        }
    }
    Rectangle {
        width: root.width
        height: body.height + 2 * Livery.spacePanel
        radius: Livery.radiusCard
        color: Livery.bgPanel
        border.width: Spec.line
        border.color: Livery.lineSubtle

        Column {
            id: body
            x: Livery.spacePanel
            y: Livery.spacePanel
            width: parent.width - 2 * x
            spacing: Livery.spaceIconLabel

            Label {
                width: parent.width
                type: Livery.typeCaptionPointer
                color: Livery.textSecondary
                wrapMode: Text.WordWrap
                text: root.why
                visible: text !== ""
            }
            Repeater {
                model: root.facts

                Item {
                    id: fact

                    required property var modelData

                    width: body.width
                    height: value.implicitHeight

                    Label {
                        id: name
                        width: Math.min(implicitWidth, parent.width / 2)
                        elide: Text.ElideRight
                        type: Livery.typeCaptionPointer
                        color: Livery.textTertiary
                        text: fact.modelData[0]
                    }
                    Label {
                        id: value
                        anchors.right: parent.right
                        width: Math.min(implicitWidth, parent.width - name.width - Livery.spacePanel)
                        elide: Text.ElideRight
                        type: Livery.typeLabelPointer
                        color: Livery.textBody
                        text: String(fact.modelData[1])
                    }
                }
            }
            Column {
                id: extra
                width: parent.width
                spacing: Livery.spaceIconLabel
                visible: children.length > 0
            }
        }
    }
}
