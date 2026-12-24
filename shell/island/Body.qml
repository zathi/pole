import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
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
    property string picture // the cover of what plays
    property bool pictured: false // it is the ground now
    property bool there: false // it has loaded; the one before stays until the next has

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

    // A line that looks as heavy on a curve as on a straight side. Drawn at its
    // own size a 1 px curve comes out thinner, so it is drawn large and brought
    // down. A curve also shares its light between two pixels, and a screen shows
    // two halves darker than one whole: the second pass gives that back.
    component Fine: Item {
        id: fine

        default property alias lines: large.data
        readonly property real room: 2 // for what lies outside the body
        readonly property real k: QsWindow.window?.k ?? 1

        x: -Spec.ear - room
        y: root.hang > 0 ? 0 : -room
        width: root.width + 2 * (Spec.ear + room)
        height: root.height + room - y
        layer.enabled: visible
        layer.textureSize: Qt.size(Math.ceil(width * k), Math.ceil(height * k))

        Item {
            id: once
            anchors.fill: parent
            layer.enabled: fine.visible
            layer.textureSize: Qt.size(fine.layer.textureSize.width * Spec.fine, fine.layer.textureSize.height * Spec.fine)
            layer.mipmap: true
            layer.smooth: true

            Layer {
                id: large
                x: -fine.x
                y: -fine.y
            }
        }
        ShaderEffectSource {
            anchors.fill: parent
            sourceItem: once
            textureSize: fine.layer.textureSize
        }
    }

    // The flag is drawn opaque on a layer of its own, and the layer gets the
    // opacity: joins never show twice. The glow is that same line, blurred.
    Item {
        id: rim

        readonly property real room: 2 * Kit.Spec.rimGlow
        readonly property real line: root.alarm ? Spec.criticalLine : Kit.Spec.line
        property color color: Livery.signalAsk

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
                color = root.flag === "critical" ? Livery.signalCritical : Livery.signalAsk;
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
    }

    Layer { Line { fillColor: Livery.bgFloat } }
    // the cover, cropped to its middle, under a shade that keeps what is on it readable
    Item {
        id: cover
        x: -Spec.ear
        width: root.width + 2 * Spec.ear
        height: root.height
        visible: opacity > 0
        opacity: root.pictured ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.fade } }
        layer.enabled: visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: shape
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }

        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Spec.fullWidth + 2 * Spec.ear
            height: Spec.fullHeightNow
            source: root.picture
            sourceSize: Qt.size(2 * width, 2 * height)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            retainWhileLoading: true
            onStatusChanged: if (status !== Image.Loading) root.there = status === Image.Ready
        }
        Rectangle {
            width: parent.width
            height: Spec.fullHeightNow
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(Dark.bgPanel, Spec.shadeTop) }
                GradientStop { position: Spec.shadeTabs; color: Qt.alpha(Dark.bgPanel, Spec.shadeTop) }
                GradientStop { position: Spec.shadeHigh; color: Qt.alpha(Dark.bgPanel, Spec.shadeHighOpacity) }
                GradientStop { position: Spec.shadeLow; color: Qt.alpha(Dark.bgPanel, Spec.shadeLowOpacity) }
                GradientStop { position: 1; color: Qt.alpha(Dark.bgPanel, Spec.shadeBottom) }
            }
        }
    }
    Item {
        id: shape
        x: cover.x
        width: cover.width
        height: cover.height
        visible: false
        layer.enabled: cover.visible

        Layer { x: Spec.ear; Line { fillColor: Livery.bgInverse } }
    }
    Fine {
        visible: root.hang < 1
        opacity: Livery.lineHairline.a * (1 - root.hang)
        Line {
            strokeColor: Qt.alpha(Livery.lineHairline, 1)
            strokeWidth: Kit.Spec.line
            grow: -Kit.Spec.line / 2
        }
    }
    // over the black, whose soft edge would eat into it
    Fine {
        visible: opacity > 0
        opacity: rim.opacity * (root.alarm ? 1 : Kit.Spec.rimOpacity)
        Line { strokeColor: rim.color; strokeWidth: rim.line; grow: rim.line / 2 }
    }

    Fine {
        visible: root.saver && root.flag === ""
        opacity: Kit.Spec.rimOpacity
        Line {
            strokeColor: Livery.textPrimary
            strokeWidth: Kit.Spec.line
            grow: -Kit.Spec.line / 2
        }
    }

    Layer {
        visible: opacity > 0
        opacity: root.passing ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.fade } }

        Line {
            strokeColor: Livery.textPrimary
            strokeWidth: Kit.Spec.line
            grow: -Kit.Spec.line / 2
            strokeGradient: RadialGradient {
                centerX: root.near.x
                centerY: root.near.y
                focalX: centerX
                focalY: centerY
                centerRadius: Spec.edgeReach
                GradientStop { position: 0; color: Qt.alpha(Livery.textPrimary, Spec.edgeLight) }
                GradientStop { position: 1; color: Qt.alpha(Livery.textPrimary, 0) }
            }
        }
    }

    Fine {
        visible: root.trace > 0
        Line {
            strokeColor: Livery.textPrimary
            strokeWidth: Spec.traceLine
            grow: -Spec.traceLine / 2
            trim.end: root.trace
        }
    }
}
