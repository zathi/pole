import QtQuick
import qs
import qs.kit
import qs.launcher

// One piece of the launcher in tiles.
Item {
    id: root

    property alias color: face.color
    default property alias content: face.data

    Elevation {
        anchors.fill: parent
        elevation: Spec.tileElevation(Livery.theme === "light")
        radius: face.radius
    }
    Rectangle {
        id: face
        anchors.fill: parent
        radius: Livery.radiusCard
        color: Livery.bgGroup
    }
}
