import QtQuick
import qs

// On or off, at once. A key in a slot: raised when off, latched down and lit
// when on. If it needs Save, use a Checkbox.
Control {
    id: root

    property bool on: false
    readonly property bool sunk: on || held
    property bool settled: false // a colour moves only once it is on screen

    signal toggled(bool on)

    implicitWidth: Spec.toggleWidth
    implicitHeight: Livery.sizeHeightKey
    radius: Livery.radiusKey
    keys: [Qt.Key_Space]
    Accessible.role: Accessible.CheckBox
    Accessible.checkable: true
    Accessible.checked: on

    onClicked: toggled(!on)

    Timer {
        interval: 0
        running: root.Window.window !== null
        onTriggered: root.settled = true
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: !root.enabled ? root.look.bgGroup
            : root.on ? (root.hovered ? root.look.lineDefault : root.look.bgHover)
            : root.hovered ? root.look.bgHover : root.look.bgControl
        border.width: Spec.line
        border.color: root.look.lineDefault
        Behavior on color { enabled: root.settled; ColorAnimation { duration: Motion.morph } }
    }

    // the lip shows under the face, thinner when the key is down. No token for the
    // lit one: the nearest livery has
    Rectangle {
        id: key
        x: root.on ? root.width - width - Spec.toggleInset : Spec.toggleInset
        y: Spec.toggleInset + (root.sunk ? Spec.toggleLipDown : 0)
        width: Spec.toggleKeyWidth
        height: Spec.toggleKeyHeight - (root.sunk ? Spec.toggleLipDown : 0)
        radius: Spec.toggleKeyRadius
        color: !root.enabled ? root.look.lineDefault : root.on ? root.look.textSecondary : root.look.textDisabled
        Behavior on x { Morph {} }
        Behavior on color { enabled: root.settled; ColorAnimation { duration: Motion.morph } }

        Rectangle {
            width: parent.width
            height: parent.height - (!root.enabled ? 0 : root.sunk ? Spec.toggleLipDown : Spec.toggleLip)
            radius: parent.radius
            color: !root.enabled ? root.look.lineDefault : root.on ? root.look.textPrimary : root.look.textTertiary
            Behavior on color { enabled: root.settled; ColorAnimation { duration: Motion.morph } }
        }
    }
}
