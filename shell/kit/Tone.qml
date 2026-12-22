pragma Singleton

import QtQuick
import Quickshell
import qs

// Steps on the primary surface that livery draws on boards 09 and 09d but does
// not publish as tokens. Each lies on the line from the inverse surface to body
// text, so it follows every theme.
Singleton {
    readonly property color primaryHover: along(-0.35)
    readonly property color primaryPressed: Livery.textBody
    readonly property color primaryLip: along(1.8)
    readonly property color scrim: Qt.alpha(Livery.palettes.dark["bg.float"], Spec.scrim)

    function along(t: real): color {
        const a = Livery.bgInverse, b = Livery.textBody;
        const step = (from, to) => Math.max(0, Math.min(1, from + (to - from) * t));
        return Qt.rgba(step(a.r, b.r), step(a.g, b.g), step(a.b, b.b), 1);
    }
}
