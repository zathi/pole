import QtQuick
import qs.kit

// One piece of the launcher in tiles.
Item {
    id: root

    property color color: "transparent" // anything else is flat, as under the pointer
    property bool bare: false // its ground is drawn elsewhere
    default property alias content: face.content

    TileSurface {
        id: face
        anchors.fill: parent
        color: root.color
        visible: !root.bare
    }
}
