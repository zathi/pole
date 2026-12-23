import QtQuick
import QtQuick.Effects
import Quickshell
import qs
import qs.kit
import qs.launcher

// An app's own icon, grey until it is the selected one. An app without one gets
// livery's glyph.
Item {
    id: root

    property string name
    property bool coloured: true
    property real grey: coloured ? 0 : 1
    Behavior on grey { Glide {} }

    Image {
        id: image
        anchors.fill: parent
        source: root.name === "" ? "" : root.name.startsWith("/") ? "file://" + root.name : Quickshell.iconPath(root.name, true)
        sourceSize: Qt.size(2 * width, 2 * height)
        asynchronous: true
        visible: root.grey === 0
    }
    MultiEffect {
        anchors.fill: image
        source: image
        saturation: -root.grey
        visible: root.grey > 0 && image.status === Image.Ready
    }
    Icon {
        anchors.centerIn: parent
        name: "window"
        color: Livery.textSecondary
        visible: image.source.toString() === "" || image.status === Image.Error
    }
}
