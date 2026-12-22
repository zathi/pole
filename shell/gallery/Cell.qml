import QtQuick
import qs
import qs.kit

// One part on its tile, named above in mono, as on livery's board 08.
Column {
    id: root

    property string name
    property string note
    property color ground: Livery.bgGroup
    default property alias content: stage.data

    spacing: Livery.spaceIconLabel

    Label {
        type: Livery.typeLabelPointer
        font.capitalization: Font.AllUppercase
        color: Livery.textTertiary
        text: root.name
    }

    Rectangle {
        width: root.width
        height: 2 * Livery.sizeHeightTouch
        radius: Livery.radiusControlL
        color: root.ground

        Row {
            id: stage
            anchors.centerIn: parent
            height: parent.height
            spacing: Livery.spaceControls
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
