import QtQuick
import Quickshell.Widgets
import qs

// You hit a limit. Pushing past an end stretches the bar like elastic, and the
// stretched part is the kerb, a small striped pill. It resists from
// the first pixel, and more the further it goes. release() lets all of it go at
// once, with no bounce. Every
// slider and scroll end uses this one.
Item {
    id: root

    property real over: 0 // px pushed past the end
    // half the longest kerb after a pull of kerbPull, and never quite all of it
    property real reach: over > 0 ? Spec.kerbMax * over / (over + Spec.kerbPull) : 0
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
        // the tension goes in the first instant, then it is home
        NumberAnimation {
            duration: Spec.kerbSnap
            easing.type: Easing.OutCubic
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
