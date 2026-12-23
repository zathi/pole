import QtQuick
import qs
import qs.kit
import qs.settings

// A larger toggle, for what turns on or off all that the page is about.
Control {
    id: root

    property bool on: false

    signal toggled(bool on)

    implicitWidth: Spec.bigToggleWidth
    implicitHeight: Livery.sizeHeightField
    keys: [Qt.Key_Space]
    Accessible.role: Accessible.CheckBox
    Accessible.checkable: true
    Accessible.checked: on
    onClicked: toggled(!on)

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.on || root.hovered ? root.look.bgHover : root.look.bgControl
        border.width: Spec.line
        border.color: root.look.lineDefault
    }
    Rectangle {
        x: root.on ? root.width - width - y : y
        y: (parent.height - height) / 2
        width: Spec.bigToggleKey
        height: width
        radius: Livery.radiusControlS
        color: root.on ? root.look.textPrimary : root.look.textTertiary
        Behavior on x { Morph {} }
    }
}
