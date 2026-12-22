import QtQuick
import Quickshell
import qs

// A key that works right here. The main modifier is always written mod, and
// every key is in lowercase, however it is passed.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property string text
    property bool inverse: false // on the primary button
    property bool down: false
    property bool hovered: false

    implicitWidth: Math.max(implicitHeight, label.implicitWidth + 2 * Spec.keyPadding)
    implicitHeight: Livery.sizeHeightKey

    Rectangle {
        anchors.fill: parent
        radius: Livery.radiusKey
        color: root.look.lineDefault
        visible: !root.inverse && !root.down
    }
    Rectangle {
        width: parent.width
        height: parent.height - (root.inverse || root.down ? 0 : Spec.keyLip)
        radius: Livery.radiusKey
        color: root.inverse ? root.look.keyInverseBg : root.down ? root.look.bgGroup : root.hovered ? root.look.bgHover : root.look.keyBg
    }
    Label {
        id: label
        anchors.centerIn: parent
        type: Livery.typeLabelPointer
        font.weight: Spec.partWeight
        font.letterSpacing: 0
        font.capitalization: Font.AllLowercase
        // the inverse cap is chalk in every theme, so its letter is ink in every theme
        color: root.inverse ? Livery.palettes.dark["text.inverse"] : root.enabled ? root.look.textPrimary : root.look.textDisabled
        text: root.text
    }
}
