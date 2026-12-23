import QtQuick
import qs
import qs.kit as Kit

// Around the selected one, where a darker ground would not show: a tile or a picture.
Rectangle {
    anchors.fill: parent
    color: "transparent"
    border.width: Kit.Spec.focusLine
    border.color: Livery.signalSelect
}
