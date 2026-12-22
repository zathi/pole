import QtQuick
import qs

// You hit a limit. It grows only while something pushes past an end, and springs
// back on release(). Every slider and scroll end uses this one.
Item {
    id: root

    property real over: 0 // px pushed past the end
    readonly property real reach: Math.max(0, Math.min(Spec.kerbMax, over))
    property bool pushing: false

    // follow a pointer: how far past the end it is
    function push(distance: real): void {
        pushing = true;
        over = distance;
    }

    // a key press or a wheel notch past the end
    function step(): void {
        push(reach + Spec.kerbStep);
    }

    function release(): void {
        pushing = false;
        over = 0;
    }

    implicitWidth: reach
    implicitHeight: Spec.kerbHeight
    clip: true

    Behavior on implicitWidth {
        enabled: !root.pushing
        Morph {}
    }

    Rectangle {
        width: parent.width
        height: parent.height
        radius: Spec.kerbRadius
        color: "transparent"
        clip: true

        Repeater {
            model: Math.ceil(Spec.kerbMax / Spec.kerbStripe)

            Rectangle {
                required property int index

                x: index * Spec.kerbStripe
                width: Spec.kerbStripe
                height: Spec.kerbHeight
                color: index % 2 === 0 ? Livery.signalCritical : Livery.textPrimary
            }
        }
    }
}
