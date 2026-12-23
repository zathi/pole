import QtQuick
import Quickshell
import qs

// An amount. Drag anywhere on it, arrows step, Shift steps ten. The wheel steps
// too, but on a page that scrolls it scrolls the page. Past an end it stretches
// into the kerb. The number is always on show.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property real value: 0
    property real from: 0
    property real to: 100
    property real step: 1
    property string text: value >= to ? "MAX" : String(Math.round(value))
    property bool showValue: true
    property string demo: "" // gallery only
    property real high: to // past this the bar is lit in another colour
    property color ground: root.look.bgPanel // cut around the handle
    property bool round: false // a thinner bar with a round handle: the Mod panel

    readonly property real part: Math.max(0, Math.min(1, (value - from) / (to - from)))
    readonly property bool ringed: demo === "focus" || (activeFocus && Modality.keys)
    readonly property bool held: demo === "press" || area.pressed
    readonly property bool handled: enabled && (held || ringed || demo === "hover" || area.containsMouse)

    signal moved(real value)

    function ask(next: real): void {
        const v = Math.max(from, Math.min(to, from + Math.round((next - from) / step) * step));
        if (v !== value)
            moved(v);
    }

    // a key or a wheel notch; past an end it only stretches
    function nudge(by: real): void {
        if (by > 0 && value >= to)
            high.step();
        else if (by < 0 && value <= from)
            low.step();
        else
            ask(value + by);
    }

    // something around it scrolls, so the wheel is not for the amount
    function paged(): bool {
        for (let at = parent; at; at = at.parent) {
            if (at instanceof Flickable && at.interactive)
                return true;
        }
        return false;
    }

    function letGo(): void {
        high.release();
        low.release();
    }

    implicitWidth: Spec.sliderWidth
    implicitHeight: Livery.sizeTargetPointer
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: text
    onActiveFocusChanged: if (!activeFocus) letGo()

    Keys.onPressed: event => {
        Modality.keys = true;
        const by = step * (event.modifiers & Qt.ShiftModifier ? 10 : 1);
        const act = {
            [Qt.Key_Left]: () => nudge(-by),
            [Qt.Key_Right]: () => nudge(by),
            [Qt.Key_Home]: () => ask(from),
            [Qt.Key_End]: () => ask(to)
        };
        if (!act[event.key])
            return;
        act[event.key]();
        event.accepted = true;
    }
    Keys.onReleased: event => {
        if (!event.isAutoRepeat)
            letGo();
    }

    Item {
        id: track
        width: parent.width - (root.showValue ? Spec.sectorGap + Spec.kerbMax + number.width : 0)
        height: parent.height

        Sectors {
            id: bar
            width: parent.width
            height: root.round ? Spec.sectorHeight : Spec.sliderTrack
            anchors.verticalCenter: parent.verticalCenter
            radius: root.round ? Spec.sectorRadius : Spec.sliderTrackRadius
            value: root.part
            high: root.enabled ? (root.high - root.from) / (root.to - root.from) : 1
            lit: root.enabled ? root.look.textPrimary : root.look.textDisabled
            unlit: root.enabled ? root.look.lineDefault : root.look.bgHover
        }
        Rectangle {
            anchors.centerIn: handle
            width: handle.width + 2 * Spec.sliderHandleRing
            height: handle.height + 2 * Spec.sliderHandleRing
            radius: width / 2
            color: root.ground
            visible: root.handled
        }
        Rectangle {
            id: handle
            x: root.part * track.width - width / 2
            anchors.verticalCenter: parent.verticalCenter
            width: root.round ? Spec.sliderKnob : Spec.sliderHandleWidth
            height: root.round ? Spec.sliderKnob : root.held ? Spec.sliderHandlePressed : Spec.sliderHandleHeight
            radius: width / 2
            color: root.look.textPrimary
            visible: root.handled

            FocusRing {
                on: root.ringed
                around: handle.radius
            }
        }
        Kerb {
            id: high
            anchors.left: bar.right
            anchors.leftMargin: Spec.sectorGap
            anchors.verticalCenter: parent.verticalCenter
        }
        Kerb {
            id: low
            anchors.right: bar.left
            anchors.rightMargin: Spec.sectorGap
            anchors.verticalCenter: parent.verticalCenter
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            preventStealing: true
            cursorShape: Qt.PointingHandCursor

            function follow(x: real): void {
                root.ask(root.from + (root.to - root.from) * x / width);
                high.push(Math.max(0, x - width));
                low.push(Math.max(0, -x));
            }

            onPressed: event => {
                Modality.keys = false;
                root.forceActiveFocus(Qt.MouseFocusReason);
                follow(event.x);
            }
            onPositionChanged: event => { if (pressed) follow(event.x); }
            onReleased: root.letGo()
            onCanceled: root.letGo()
            onWheel: event => {
                const by = event.angleDelta.y || event.angleDelta.x;
                if (by === 0 || root.paged()) {
                    event.accepted = false;
                    return;
                }
                root.nudge(by > 0 ? root.step : -root.step);
                settle.restart();
            }
        }
        Timer {
            id: settle
            interval: Spec.kerbWheelHold
            onTriggered: root.letGo()
        }
    }

    Label {
        id: number
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(Spec.sliderValueWidth, implicitWidth)
        horizontalAlignment: Text.AlignRight
        type: Livery.typeLabelPointer
        font.pixelSize: Spec.monoField * grow
        font.weight: Spec.partWeight
        font.letterSpacing: 0
        color: root.enabled ? root.look.textPrimary : root.look.textDisabled
        text: root.text
        visible: root.showValue
    }
}
