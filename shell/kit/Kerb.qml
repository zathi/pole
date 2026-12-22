import QtQuick
import Quickshell.Widgets
import qs

// You hit a limit. Pushing past an end stretches the bar like elastic, and the
// stretched part is the kerb, a small striped pill. The further it goes, the
// harder it pulls. release() slings it back in one go, with no bounce. Every
// slider and scroll end uses this one.
Item {
    id: root

    property real over: 0 // px pushed past the end
    // elastic: half the longest kerb after pulling as far as its length
    property real reach: over > 0 ? Spec.kerbMax * over / (over + Spec.kerbMax) : 0
    property bool pushing: false

    // follow a pointer: how far past the end it is
    function push(distance: real): void {
        pushing = true;
        over = distance;
    }

    // a key press or a wheel notch past the end
    function step(): void {
        push(Math.max(0, over) + Spec.kerbStep);
    }

    function release(): void {
        pushing = false;
        over = 0;
    }

    implicitWidth: reach
    implicitHeight: Spec.kerbHeight

    Behavior on reach {
        enabled: !root.pushing && !Motion.reduced
        // a released spring speeds up all the way home, whatever the distance
        NumberAnimation {
            duration: Spec.kerbSling
            easing.type: Easing.InSine
        }
    }

    ClippingRectangle {
        anchors.fill: parent
        radius: Math.min(width, height) / 2
        color: "transparent"

        Repeater {
            model: Math.ceil(Spec.kerbMax / Spec.kerbStripe)

            Rectangle {
                required property int index

                x: index * Spec.kerbStripe
                width: Spec.kerbStripe
                height: Spec.kerbHeight
                // a painted object, not a signal: red and chalk in every theme
                color: Livery.palettes.dark[index % 2 === 0 ? "signal.critical" : "text.primary"]
            }
        }
    }
}
