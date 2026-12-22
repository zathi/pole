pragma Singleton

import QtQuick
import Quickshell
import qs

// The only place that decides whether things move. Every animation takes its
// duration from ms(), so reduced motion jumps straight to the end state.
Singleton {
    id: root

    readonly property bool systemReduced:
        Application.styleHints.accessibility.motionPreference === Qt.MotionPreference.ReducedMotion
    property bool forceReduced: false // Settings and power saver
    readonly property bool reduced: systemReduced || forceReduced

    readonly property int morph: ms(Livery.durationMorph)
    readonly property int fade: ms(Livery.durationContentFade)
    readonly property int delay: ms(Livery.durationContentDelay)

    function ms(duration: int): int {
        return reduced ? 0 : duration;
    }
}
