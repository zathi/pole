import QtQuick
import QtQuick.Shapes
import qs
import qs.kit
import qs.services
import qs.settings

// livery's one movement, and its easing drawn as it is: time goes right, the way
// covered goes up.
Hero {
    id: root

    readonly property var ease: Livery.easingDefault
    property bool there: true
    readonly property var view: Draft.view
    readonly property bool saver: view.followPowerSaver && Power.profile === "power saver"
    readonly property bool reduced: Motion.systemReduced || view.reduceMotion || saver
    readonly property int time: reduced ? 0 : Livery.durationMorph

    function play(): void {
        run.stop();
        there = false;
        run.start();
    }

    label: "Motion"
    title: reduced ? "Instant" : `${time} ms`
    caption: Draft.touched === "followPowerSaver" ? (view.followPowerSaver ? "Instant while power saver is on" : "The same with power saver on")
        : reduced ? "Reduced: every change is instant" : `Every change of size takes ${time} ms`
    buttons: [
        Button { text: "Play"; onClicked: root.play() }
    ]

    Connections {
        target: Draft
        function onTouch(): void { root.play(); }
    }
    SequentialAnimation {
        id: run
        PauseAnimation { duration: root.time }
        ScriptAction { script: root.there = true }
    }

    Item {
        id: curve
        x: root.upright ? (parent.width - width) / 2 : parent.width - width - Spec.curveRight
        y: root.upright ? Spec.uprightTop : Spec.curveTop
        visible: root.upright || root.width >= Spec.sampleLeast
        width: Math.min(Spec.curveWidth, parent.width - 2 * Spec.heroPadding)
        height: Spec.curveHeight

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Livery.textTertiary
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
            color: Livery.textPrimary
            x: (root.there ? curve.width : 0) - width / 2
            y: (root.there ? 0 : curve.height) - height / 2
            // it jumps back to the start, then goes
            Behavior on x { enabled: root.there; NumberAnimation { duration: root.time } }
            Behavior on y { enabled: root.there; Morph { duration: root.time } }
        }
    }
}
