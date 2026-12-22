import QtQuick
import Quickshell.Widgets
import qs

// You hit a limit. A small striped pill that grows only while something pushes
// past an end, and springs back on release(). Every slider and scroll end uses
// this one. On the way back it passes zero: whatever it sits against shortens by
// recoil, so the end gives a little and settles.
Item {
    id: root

    property real over: 0 // px pushed past the end
    readonly property real target: Math.max(0, Math.min(Spec.kerbMax, over))
    property real reach: target
    readonly property real recoil: Math.max(0, -reach)
    property bool pushing: false

    // follow a pointer: how far past the end it is
    function push(distance: real): void {
        pushing = true;
        over = distance;
    }

    // a key press or a wheel notch past the end
    function step(): void {
        push(target + Spec.kerbStep);
    }

    function release(): void {
        pushing = false;
        over = 0;
    }

    implicitWidth: Math.max(0, reach)
    implicitHeight: Spec.kerbHeight

    Behavior on reach {
        enabled: !root.pushing && !Motion.reduced
        SpringAnimation {
            spring: Spec.kerbSpring
            damping: Spec.kerbDamping
            epsilon: Spec.kerbSettle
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
