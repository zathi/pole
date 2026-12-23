import QtQuick
import QtQuick.Shapes
import Quickshell
import qs

// One thin film over what is about to go, pulled off by its top right corner, like
// a visor's. Put it over the thing and give the thing `remains` as its opacity.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property real radius: Livery.radiusControlL
    property bool lifted: false // the corner shows that there is one
    readonly property bool pulled: off > 0
    property real off: 0 // 0 is on, 1 is gone
    readonly property real remains: 1 - off

    function pull(): void {
        away.restart();
    }
    // what was under it is gone, and the next thing starts whole
    function reset(): void {
        away.stop();
        off = 0;
    }

    enabled: false

    Morph {
        id: away
        target: root
        property: "off"
        from: 0
        to: 1
    }

    Item {
        anchors.fill: parent
        visible: root.off > 0
        opacity: root.remains
        rotation: Spec.filmTurn * root.off
        transformOrigin: Item.BottomLeft
        transform: Translate {
            x: Spec.filmX * root.width * root.off
            y: -Spec.filmY * root.height * root.off
        }

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: -1
                fillGradient: LinearGradient {
                    x1: root.width
                    y1: 0
                    x2: 0
                    y2: root.height
                    GradientStop { position: 0; color: Qt.alpha(root.look.textPrimary, Spec.filmEdge) }
                    GradientStop { position: 0.4; color: Qt.alpha(root.look.textPrimary, Spec.filmMiddle) }
                    GradientStop { position: 0.6; color: Qt.alpha(root.look.textPrimary, 0) }
                }

                PathRectangle {
                    width: root.width
                    height: root.height
                    radius: root.radius
                }
            }
        }
    }

    // the corner, folded over
    Shape {
        id: corner
        readonly property real side: Spec.filmCorner
        property real fold: root.lifted && !root.pulled ? 1 : 0

        anchors.right: parent.right
        width: side
        height: side
        visible: fold > 0
        scale: fold
        transformOrigin: Item.TopRight
        preferredRendererType: Shape.CurveRenderer

        Behavior on fold { Morph {} }

        ShapePath {
            strokeWidth: -1
            fillColor: Qt.alpha(root.look.textPrimary, Spec.filmCornerOpacity)
            startX: 0
            startY: 0
            PathLine { x: corner.side; y: corner.side }
            PathLine { x: Livery.radiusKey; y: corner.side }
            PathArc { x: 0; y: corner.side - Livery.radiusKey; radiusX: Livery.radiusKey; radiusY: Livery.radiusKey }
            PathLine { x: 0; y: 0 }
        }
    }
}
