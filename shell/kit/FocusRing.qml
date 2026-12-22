import QtQuick
import qs

// The purple ring, around whatever has the keyboard. Fills its parent.
Rectangle {
    property bool on: false
    property real around: 0 // radius of the surface it surrounds

    readonly property int reach: Spec.focusGap + Spec.focusLine

    anchors.fill: parent
    anchors.margins: -reach
    radius: around + reach
    color: "transparent"
    border.width: Spec.focusLine
    border.color: Livery.focusRing
    visible: on
}
