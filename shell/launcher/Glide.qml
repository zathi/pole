import QtQuick
import qs
import qs.kit

// From one item to the next: livery's easing at its shorter duration. At the
// morph's 330 ms a held key would leave it almost two rows behind.
NumberAnimation {
    duration: Motion.fade
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Livery.easingDefault
}
