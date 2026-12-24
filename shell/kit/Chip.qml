import QtQuick
import Quickshell
import qs

// A label that does nothing: a difference on a rule, or an outlined tag. A state
// is a Status.
Rectangle {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property string text
    property bool tag: false

    implicitWidth: label.implicitWidth + 2 * (tag ? Spec.tagPaddingX : Spec.deltaPaddingX)
    implicitHeight: label.implicitHeight + 2 * (tag ? Spec.tagPaddingY : Spec.deltaPaddingY)
    radius: Livery.radiusKey
    color: tag ? "transparent" : root.look.lineSubtle
    border.width: Spec.line
    border.color: root.look.lineDefault

    Label {
        id: label
        anchors.centerIn: parent
        type: Livery.typeLabelPointer
        font.pixelSize: Spec.monoField * grow
        font.weight: Spec.partWeight
        font.letterSpacing: 0
        color: root.tag ? root.look.textTertiary : root.look.textBody
        text: root.text
    }
}
