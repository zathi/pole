import QtQuick
import QtQuick.Shapes
import Quickshell
import qs
import qs.kit
import qs.config
import qs.settings

// The island as it sits on this screen, drawn: the real one belongs to another
// folder. It takes the shape you pick, in the same morph.
Item {
    id: root

    property bool hangs: Config.now.islandShape === "notch"
        || Config.now.islandShape === "auto" && (Shared.hanging[QsWindow.window?.screen?.name ?? ""] ?? false)
    property bool open: false
    property real hang: hangs ? 1 : 0
    default property alias content: body.data

    readonly property real radius: open ? Spec.openRadius : Spec.restRadius
    readonly property real corner: radius * (1 - hang)
    readonly property real ear: Spec.ear * hang

    // hanging, the ears count in the width at rest
    width: open ? Spec.openWidth : Spec.restWidth - 2 * Spec.ear * hang
    height: open ? Spec.openHeight : Spec.restHeight
    y: Spec.islandTop * (1 - hang)

    Behavior on hang { Morph {} }
    Behavior on width { Morph {} }
    Behavior on height { Morph {} }

    component Ear: Shape {
        id: ear
        property bool flip: false
        y: 0
        width: root.ear
        height: root.ear
        visible: root.hang > 0
        preferredRendererType: Shape.CurveRenderer
        transform: Scale { origin.x: ear.width / 2; xScale: ear.flip ? -1 : 1 }

        ShapePath {
            strokeWidth: -1
            fillColor: Dark.bgFloat
            PathLine { x: root.ear; y: 0 }
            PathLine { x: root.ear; y: root.ear }
            PathArc { x: 0; y: 0; radiusX: root.ear; radiusY: root.ear; direction: PathArc.Counterclockwise }
        }
    }
    Ear { x: -root.ear }
    Ear { x: root.width; flip: true }

    Rectangle {
        anchors.fill: parent
        color: Dark.bgFloat
        topLeftRadius: root.corner
        topRightRadius: root.corner
        bottomLeftRadius: root.radius
        bottomRightRadius: root.radius
        border.width: Spec.line
        border.color: Qt.alpha(Dark.lineHairline, Dark.lineHairline.a * (1 - root.hang))
    }
    Item {
        id: body
        anchors.fill: parent
        clip: true
    }
}
