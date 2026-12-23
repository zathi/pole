import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.panels

// A level with its name: brightness or volume. Keys and the wheel go 5 at a time,
// 1 with shift, as everywhere in Pole; past an end the kerb takes the push.
Item {
    id: root

    property string name
    property real value
    property alias high: slider.high
    property var step: (up, small) => false // of the service: false at the end

    signal moved(real value)

    function go(up: bool, small: bool): void {
        if (enabled && !step(up, small))
            slider.nudge(up ? 1 : -1);
    }

    implicitHeight: slider.implicitHeight

    SmallLabel {
        anchors.verticalCenter: parent.verticalCenter
        text: root.name
    }
    Slider {
        id: slider
        x: Spec.level
        width: parent.width - x
        value: root.value
        Accessible.name: `${root.name} ${text}`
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
