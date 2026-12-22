import QtQuick
import qs

// One short value beside what it describes: a count, a difference, a tag. It
// sits in the flow and never floats.
Rectangle {
    id: root

    property alias text: label.text

    implicitWidth: Math.max(implicitHeight, label.implicitWidth
        + 2 * (text.length > 1 ? Spec.pillPadding : Spec.pillPaddingCount))
    implicitHeight: Livery.sizeHeightKey
    radius: height / 2
    color: Livery.bgFloat

    Rectangle {
        anchors.fill: parent
        anchors.margins: -Spec.line
        radius: height / 2
        color: "transparent"
        border.width: Spec.line
        border.color: Livery.lineHairline
    }

    Label {
        id: label
        anchors.centerIn: parent
        type: Livery.typeLabelPointer
        font.weight: Spec.pillWeight
        font.letterSpacing: Spec.pillTracking * type.size
        color: Livery.textBody
    }
}
