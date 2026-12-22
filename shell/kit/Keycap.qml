import QtQuick
import qs

// A key that works right here. The main modifier is always written mod, and
// every key is in lowercase, however it is passed.
Item {
    id: root

    property string text
    property bool inverse: false // on the primary button
    property bool down: false
    property bool hovered: false

    implicitWidth: Math.max(implicitHeight, label.implicitWidth + 2 * Spec.keyPadding)
    implicitHeight: Livery.sizeHeightKey

    Rectangle {
        anchors.fill: parent
        radius: Livery.radiusKey
        color: Livery.lineDefault
        visible: !root.inverse && !root.down
    }
    Rectangle {
        width: parent.width
        height: parent.height - (root.inverse || root.down ? 0 : Spec.keyLip)
        radius: Livery.radiusKey
        color: root.inverse ? Livery.keyInverseBg : root.down ? Livery.bgGroup : root.hovered ? Livery.bgHover : Livery.keyBg
    }
    Label {
        id: label
        anchors.centerIn: parent
        type: Livery.typeLabelPointer
        font.weight: Spec.partWeight
        font.letterSpacing: 0
        font.capitalization: Font.AllLowercase
        // the inverse cap is chalk in every theme, so its letter is ink in every theme
        color: root.inverse ? Livery.palettes.dark["text.inverse"] : root.enabled ? Livery.textPrimary : Livery.textDisabled
        text: root.text
    }
}
