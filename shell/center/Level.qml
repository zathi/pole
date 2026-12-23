import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.center

// Volume or brightness: its name over its bar, or beside it in a wide tile. Keys and the
// wheel go as everywhere in Pole; past an end the kerb takes the push.
Item {
    id: root

    property bool wide: false
    property string icon
    property string name
    property real value
    property alias high: slider.high
    property var step: (up, small) => false // of the service: false at the end
    property bool listed: false
    property alias arrow: arrow

    signal moved(real value)
    signal asked

    function go(up: bool, small: bool): void {
        if (enabled && !step(up, small))
            slider.nudge(up ? 1 : -1);
    }

    readonly property color ink: enabled ? Livery.textPrimary : Livery.textDisabled

    height: wide ? Spec.levelHead : Spec.levelHead + Spec.levelGap + Spec.levelBar

    Icon {
        id: glyph
        y: (Spec.levelHead - height) / 2
        name: root.icon
        size: root.wide ? Spec.levelIconWide : Spec.levelIcon
        color: root.enabled ? Livery.textBody : Livery.textDisabled
    }
    Label {
        id: label
        x: glyph.width + (root.wide ? Livery.spaceControls : Spec.levelIconGap)
        y: (Spec.levelHead - height) / 2
        width: root.wide ? Spec.levelName : number.x - x
        elide: Text.ElideRight
        type: Livery.typeTitlePointer
        color: root.ink
        text: root.name
    }
    Slider {
        id: slider
        x: root.wide ? label.x + label.width + Livery.spaceControls : 0
        y: root.wide ? (Spec.levelHead - height) / 2 : Spec.levelHead + Spec.levelGap
        width: root.wide ? number.x - Livery.spaceControls - x : parent.width
        height: Spec.levelBar
        round: true
        showValue: false
        ground: Livery.bgGroup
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
    Label {
        id: number
        anchors.right: arrow.visible ? arrow.left : parent.right
        y: (Spec.levelHead - height) / 2
        width: Math.max(Spec.levelValue, implicitWidth)
        horizontalAlignment: Text.AlignRight
        type: Livery.typeLabelPointer
        font.pixelSize: Spec.levelValueText
        font.letterSpacing: 0
        color: root.ink
        text: slider.text
    }
    Round {
        id: arrow
        anchors.right: parent.right
        anchors.rightMargin: -Spec.levelReach
        y: (Spec.levelHead - height) / 2
        bare: true
        icon: "next"
        name: "Choose the output"
        tip: "Outputs"
        ink: Livery.textPrimary
        visible: root.listed
        onClicked: root.asked()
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
