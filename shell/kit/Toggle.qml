import QtQuick
import qs

// On or off, at once. A key in a slot: raised when off, latched down and lit
// when on. If it needs Save, use a Checkbox.
Control {
    id: root

    property bool on: false
    readonly property bool sunk: on || held

    signal toggled(bool on)

    implicitWidth: Spec.toggleWidth
    implicitHeight: Livery.sizeHeightKey
    radius: Livery.radiusKey
    keys: [Qt.Key_Space]
    Accessible.role: Accessible.CheckBox
    Accessible.checkable: true
    Accessible.checked: on

    onClicked: toggled(!on)

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: !root.enabled ? Livery.bgGroup
            : root.on ? (root.hovered ? Livery.lineDefault : Livery.bgHover)
            : root.hovered ? Livery.bgHover : Livery.bgControl
        border.width: Spec.line
        border.color: Livery.lineDefault
        Behavior on color { ColorAnimation { duration: Motion.morph } }
    }

    // the lip shows under the face, thinner when the key is down
    Rectangle {
        id: key
        x: root.on ? root.width - width - Spec.toggleInset : Spec.toggleInset
        y: Spec.toggleInset + (root.sunk ? Spec.toggleLipDown : 0)
        width: Spec.toggleKeyWidth
        height: Spec.toggleKeyHeight - (root.sunk ? Spec.toggleLipDown : 0)
        radius: Spec.toggleKeyRadius
        color: !root.enabled ? Livery.lineDefault : root.on ? Tone.primaryLip : Livery.textDisabled
        Behavior on x { Morph {} }
        Behavior on color { ColorAnimation { duration: Motion.morph } }

        Rectangle {
            width: parent.width
            height: parent.height - (!root.enabled ? 0 : root.sunk ? Spec.toggleLipDown : Spec.toggleLip)
            radius: parent.radius
            color: !root.enabled ? Livery.lineDefault : root.on ? Livery.textPrimary : Livery.textTertiary
            Behavior on color { ColorAnimation { duration: Motion.morph } }
        }
    }
}
