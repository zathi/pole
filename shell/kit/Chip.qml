import QtQuick
import qs

// A label that does nothing: a difference on a rule, or an outlined tag. A state
// is a Status.
Rectangle {
    id: root

    property string text
    property bool tag: false

    implicitWidth: label.implicitWidth + 2 * (tag ? Spec.tagPaddingX : Spec.deltaPaddingX)
    implicitHeight: label.implicitHeight + 2 * (tag ? Spec.tagPaddingY : Spec.deltaPaddingY)
    radius: Livery.radiusKey
    color: tag ? "transparent" : Livery.lineSubtle
    border.width: Spec.line
    border.color: Livery.lineDefault

    Label {
        id: label
        anchors.centerIn: parent
        type: Livery.typeLabelPointer
        font.pixelSize: root.tag ? Spec.labelSmall : type.size
        font.weight: Spec.partWeight
        font.letterSpacing: root.tag ? Spec.labelSmallTracking * Spec.labelSmall : 0
        font.capitalization: root.tag ? Font.AllUppercase : Font.MixedCase
        color: root.tag ? Livery.textTertiary : Livery.textBody
        text: root.text
    }
}
