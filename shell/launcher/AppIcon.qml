import QtQuick
import QtQuick.Effects
import Quickshell
import qs
import qs.kit

// An app's own icon, grey until it is the selected one. An app without one gets
// livery's glyph.
Item {
    id: root

    property string name
    property bool coloured: true

    Image {
        id: image
        anchors.fill: parent
        source: root.name === "" ? "" : root.name.startsWith("/") ? "file://" + root.name : Quickshell.iconPath(root.name, true)
        sourceSize: Qt.size(2 * width, 2 * height)
        asynchronous: true
        visible: root.coloured
    }
    MultiEffect {
        anchors.fill: image
        source: image
        saturation: -1
        visible: !root.coloured && image.status === Image.Ready
    }
    Icon {
        anchors.centerIn: parent
        name: "window"
        color: Livery.textSecondary
        visible: image.source.toString() === "" || image.status === Image.Error
    }
}
