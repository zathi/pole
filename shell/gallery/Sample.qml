import QtQuick
import qs
import qs.kit

// One component on its stage, named above, as on livery's board 09.
Column {
    id: root

    property string name
    property string note
    default property alias content: stage.data

    spacing: Livery.spaceControls

    Label {
        type: Livery.typeSectionPointer
        text: root.name
    }
    Rectangle {
        width: root.width
        height: Math.max(5 * Livery.sizeHeightTouch, stage.implicitHeight + 2 * Livery.spaceGroup)
        radius: Livery.radiusCard
        color: Livery.bgPanel
        border.width: Spec.line
        border.color: Livery.lineSubtle

        Column {
            id: stage
            x: Livery.spaceGroup
            width: parent.width - 2 * x
            anchors.verticalCenter: parent.verticalCenter
            spacing: Livery.spacePanel
        }
    }
    Label {
        width: root.width
        type: Livery.typeCaptionPointer
        color: Livery.textSecondary
        wrapMode: Text.WordWrap
        text: root.note
    }
}
