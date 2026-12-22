import QtQuick
import qs

// One of many, applied with Save. For an instant change use a Toggle.
Control {
    id: root

    property string text
    property bool on: false
    property bool some: false // some of what it stands for
    property bool small: false

    signal toggled(bool on)

    implicitWidth: tick.width + (text === "" ? 0 : Spec.boxGap + label.implicitWidth)
    implicitHeight: Math.max(tick.height, text === "" ? 0 : label.implicitHeight)
    radius: Spec.boxRadius
    keys: [Qt.Key_Space]
    Accessible.role: Accessible.CheckBox
    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: on

    onClicked: toggled(some || !on)

    Tick {
        id: tick
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: root.small ? Spec.boxSmall : Spec.box
        on: root.on
        some: root.some
        error: root.error
        rest: root.surface(root.look.bgControl)
    }
    Label {
        id: label
        x: tick.width + Spec.boxGap
        anchors.verticalCenter: parent.verticalCenter
        color: root.enabled ? root.look.textPrimary : root.look.textDisabled
        text: root.text
    }
}
