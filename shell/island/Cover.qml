import QtQuick
import Quickshell.Widgets
import qs
import qs.island

// A record cover. Without one there is nothing here, never a grey square.
ClippingRectangle {
    id: root

    property string source
    property real side: Spec.cover
    readonly property bool there: image.status === Image.Ready

    width: there ? side : 0
    height: side
    visible: there
    radius: Spec.coverRadius
    color: "transparent"

    Image {
        id: image
        width: root.side
        height: root.side
        source: root.source
        sourceSize: Qt.size(2 * root.side, 2 * root.side)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        retainWhileLoading: true
    }
}
