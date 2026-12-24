import QtQuick
import qs
import qs.kit
import qs.launcher

// One piece of the launcher in tiles.
Item {
    id: root

    property alias color: face.color
    property bool bare: false // its ground is drawn elsewhere
    default property alias content: face.data

    Elevation {
        anchors.fill: parent
        elevation: Spec.tileElevation(Livery.theme === "light")
        radius: face.radius
        visible: !root.bare
    }
    Ground {
        id: face
        anchors.fill: parent
        radius: Livery.radiusCard
        visible: !root.bare
    }
}
