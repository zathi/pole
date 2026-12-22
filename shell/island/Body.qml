import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import qs
import qs.kit
import qs.kit as Kit
import qs.island

// The island's black shape with what lives on its outline: the hairline, the
// flag, the light of a passing pointer and the trace of the wait.
Item {
    id: root

    property real radius: Spec.restRadius
    property real hang: 0
    property string flag: "" // "", "ask", "critical" (a state that must be seen)
    property bool saver: false // power saver: a thin white line, no glow
    property bool alarm: false // critical: a solid line and a stronger glow
    property point near: Qt.point(0, 0) // the point of the outline the pointer passes
    property bool passing: false
    property real trace: 0 // 0 to 1, a lap of the outline

    component Line: Outline {
        w: root.width
        h: root.height
        r: root.radius
        hang: root.hang
        open: true
    }
    component Layer: Shape {
        width: root.width
        height: root.height
        preferredRendererType: Shape.CurveRenderer
    }

    // The flag is drawn opaque on a layer of its own, and the layer gets the
    // opacity: joins never show twice. The glow is that same line, blurred.
    Item {
        id: rim

        readonly property real room: 2 * Kit.Spec.rimGlow
        readonly property real line: root.alarm ? Spec.criticalLine : Kit.Spec.line
        property color color: Dark.signalAsk

        visible: opacity > 0
        opacity: root.flag !== "" ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.ms(Kit.Spec.rimFade) } }

        // it keeps its colour while it fades
        Connections {
            target: root
            function onFlagChanged(): void { rim.take(); }
        }
        function take(): void {
            if (root.flag !== "")
                color = root.flag === "critical" ? Dark.signalCritical : Dark.signalAsk;
        }
        Component.onCompleted: take()

        Item {
            id: glowing
            x: -rim.room
            y: root.hang > 0 ? 0 : -rim.room
            width: root.width + 2 * rim.room
            height: root.height + rim.room - y
            opacity: root.alarm ? Spec.criticalGlow : Kit.Spec.rimGlowOpacity
            layer.enabled: true
            layer.format: ShaderEffectSource.RGBA16F
            layer.effect: MultiEffect {
                blurEnabled: true
                blur: 1
                blurMax: Kit.Spec.rimGlow
                autoPaddingEnabled: false
            }

            Layer {
                x: -glowing.x
                y: -glowing.y
                Line { fillColor: rim.color; strokeWidth: -1; grow: rim.line }
            }
        }
        Item {
            x: -rim.room
            y: root.hang > 0 ? 0 : -rim.room
            width: root.width + 2 * rim.room
            height: root.height + rim.room - y
            opacity: root.alarm ? 1 : Kit.Spec.rimOpacity
            layer.enabled: true
            layer.samples: 4

            Layer {
                x: -parent.x
                y: -parent.y
                Line { strokeColor: rim.color; strokeWidth: rim.line; grow: rim.line / 2 }
            }
        }
    }

    Layer {
        Line { fillColor: Dark.bgFloat }
        Line {
            strokeColor: Qt.alpha(Dark.lineHairline, Dark.lineHairline.a * (1 - root.hang))
            strokeWidth: Kit.Spec.line
            grow: -Kit.Spec.line / 2
        }
    }

    Layer {
        visible: root.saver && root.flag === ""
        Line {
            strokeColor: Qt.alpha(Dark.textPrimary, Kit.Spec.rimOpacity)
            strokeWidth: Kit.Spec.line
            grow: -Kit.Spec.line / 2
        }
    }

    Layer {
        visible: opacity > 0
        opacity: root.passing ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.fade } }

        Line {
            strokeColor: Dark.textPrimary
            strokeWidth: Kit.Spec.line
            grow: -Kit.Spec.line / 2
            strokeGradient: RadialGradient {
                centerX: root.near.x
                centerY: root.near.y
                focalX: centerX
                focalY: centerY
                centerRadius: Spec.edgeReach
                GradientStop { position: 0; color: Qt.alpha(Dark.textPrimary, Spec.edgeLight) }
                GradientStop { position: 1; color: Qt.alpha(Dark.textPrimary, 0) }
            }
        }
    }

    Layer {
        visible: root.trace > 0
        Line {
            strokeColor: Dark.textPrimary
            strokeWidth: Spec.traceLine
            grow: -Spec.traceLine / 2
            trim.end: root.trace
        }
    }
}
