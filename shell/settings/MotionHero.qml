import QtQuick
import QtQuick.Shapes
import qs
import qs.kit
import qs.settings

// livery's one movement, and its easing drawn as it is: time goes right, the way
// covered goes up.
Hero {
    id: root

    readonly property var ease: Livery.easingDefault
    property bool there: true

    function play(): void {
        run.stop();
        there = false;
        run.start();
    }

    shaded: false
    caption: Motion.reduced ? "reduced: every change is instant" : `every change of size takes ${Livery.durationMorph} ms`
    buttons: [
        Button { text: "play"; onClicked: root.play() }
    ]

    SequentialAnimation {
        id: run
        PauseAnimation { duration: Motion.ms(Livery.durationMorph) }
        ScriptAction { script: root.there = true }
    }

    Row {
        x: Spec.padding
        y: Spec.padding
        spacing: Livery.spaceIconLabel

        Label {
            id: number
            type: Livery.typeDisplayLPointer
            color: Dark.textPrimary
            text: Motion.morph
        }
        Label {
            anchors.baseline: number.baseline
            type: Livery.typeLabelPointer
            color: Dark.textTertiary
            text: "ms"
        }
    }

    Item {
        id: curve
        anchors.right: parent.right
        anchors.rightMargin: Spec.padding
        y: Spec.padding
        width: Spec.curveWidth
        height: Spec.curveHeight

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Dark.textTertiary
                strokeWidth: Spec.curveLine
                strokeStyle: ShapePath.DashLine
                dashPattern: [Spec.curveDash, Spec.curveDash]
                fillColor: "transparent"
                startX: 0
                startY: curve.height
                PathCubic {
                    x: curve.width
                    y: 0
                    control1X: root.ease[0] * curve.width
                    control1Y: (1 - root.ease[1]) * curve.height
                    control2X: root.ease[2] * curve.width
                    control2Y: (1 - root.ease[3]) * curve.height
                }
            }
        }
        Rectangle {
            width: Spec.curveDot
            height: Spec.curveDot
            radius: height / 2
            color: Dark.textPrimary
            x: (root.there ? curve.width : 0) - width / 2
            y: (root.there ? 0 : curve.height) - height / 2
            // it jumps back to the start, then goes
            Behavior on x { enabled: root.there; NumberAnimation { duration: Motion.morph } }
            Behavior on y { enabled: root.there; Morph {} }
        }
    }
}
