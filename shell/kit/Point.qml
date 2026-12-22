import QtQuick
import qs

// Something is on: here, live, new, changed. It switches, it never fades.
Rectangle {
    property bool on: true
    property color flag: Livery.textPrimary

    implicitWidth: Spec.point
    implicitHeight: Spec.point
    radius: height / 2
    color: on ? flag : Livery.lineDefault
}
