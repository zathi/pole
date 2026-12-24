import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.panels

// A level behind its glyph: brightness or volume. Keys and the wheel go 5 at a time,
// 1 with shift, as everywhere in Pole; past an end the kerb takes the push.
Item {
    id: root

    property string icon
    property string name
    property string word // in place of the number
    property real value
    property alias high: slider.high
    property var step: (up, small) => false // of the service: false at the end

    signal moved(real value)

    function go(up: bool, small: bool): void {
        if (enabled && !step(up, small))
            slider.nudge(up ? 1 : -1);
    }

    implicitHeight: Spec.levelRow

    Icon {
        id: glyph
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: Spec.levelIcon
        color: root.enabled ? Livery.textPrimary : Livery.textDisabled
    }
    Slider {
        id: slider
        x: glyph.width + Spec.levelGap
        width: number.x - Spec.levelGap - x
        anchors.verticalCenter: parent.verticalCenter
        round: true
        showValue: false
        ground: Livery.bgGroup
        value: root.value
        Accessible.name: `${root.name} ${root.word || text}`
        Keys.forwardTo: [keys]
        onMoved: to => root.moved(to)

        MouseArea { // only the wheel; the rest falls through to the slider
            anchors.fill: parent
            acceptedButtons: Qt.NoButton
            onWheel: event => {
                const by = event.angleDelta.y || event.angleDelta.x;
                if (by === 0)
                    return;
                root.go(by > 0, event.modifiers & Qt.ShiftModifier);
                settle.restart();
            }
        }
    }
    Label {
        id: number
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(Spec.levelValue * grow, implicitWidth)
        horizontalAlignment: Text.AlignRight
        type: root.word ? Livery.typeBodyPointer : Livery.typeLabelPointer
        font.pixelSize: Spec.levelText * grow
        font.letterSpacing: 0
        color: !root.enabled ? Livery.textDisabled : root.word ? Livery.textSecondary : Livery.textPrimary
        text: root.word || slider.text
    }
    Item {
        id: keys
        Keys.onPressed: event => {
            if (event.key !== Qt.Key_Left && event.key !== Qt.Key_Right)
                return;
            Modality.keys = true;
            root.go(event.key === Qt.Key_Right, event.modifiers & Qt.ShiftModifier);
            event.accepted = true;
        }
    }
    Timer {
        id: settle
        interval: Kit.Spec.kerbWheelHold
        onTriggered: slider.letGo()
    }
}
