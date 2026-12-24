import QtQuick
import QtQuick.Effects
import Quickshell
import qs

// livery's shadows, the hairline included. Put it before the surface it lifts,
// with the same geometry. With none given it is that of what floats, softer in light.
Item {
    id: root

    property var elevation: Spec.floating(Look.of(QsWindow.window))
    property real radius: 0

    Repeater {
        model: root.elevation

        RectangularShadow {
            required property var modelData

            anchors.fill: parent
            offset: Qt.vector2d(modelData.x, modelData.y)
            blur: modelData.blur
            spread: modelData.spread
            radius: root.radius
            color: modelData.color
            visible: blur > 0
        }
    }

    // the layer without blur is the hairline, just outside the surface
    Repeater {
        model: root.elevation.filter(layer => layer.blur === 0)

        Rectangle {
            required property var modelData

            anchors.fill: parent
            anchors.margins: -modelData.spread
            radius: root.radius + modelData.spread
            color: "transparent"
            border.width: modelData.spread
            border.color: modelData.color
        }
    }
}
