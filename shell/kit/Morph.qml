import QtQuick
import qs

// livery's one movement: 330 ms on its one easing.
NumberAnimation {
    duration: Motion.morph
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Livery.easingDefault
}
