import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets
import qs
import qs.kit
import qs.settings

// The top of a page: what its settings do, drawn, or what it is about right now,
// very large. Its name only where there is nothing better to show. It is black in
// every theme. shrink says how far the page has scrolled under it: at 1
// only the title and the buttons are left, small.
ClippingRectangle {
    id: root

    property string title
    // on a picture the words are light and the ground under them dark, in every theme
    property var ink: pictured ? Dark : Livery
    property color titleColor: ink.textPrimary
    property int size: Spec.heroName
    property int rise: Spec.heroRise // from the bottom to the title
    property var ring: null // the colour of a ring before the title
    property string label // small, at the top: what the title is
    property string caption
    property string aside // between the caption and the buttons, when there is room
    property bool pictured: false // a picture behind it, so the ground gets darker under the words
    property bool raised: false // the caption and the buttons at the top: what matters is at the bottom
    property real up: raised ? 1 : 0
    property real shrink: 0
    readonly property real rest: 1 - shrink // for what leaves as it shrinks
    property alias back: back.data // the picture, under that ground
    default property alias content: body.data // what is drawn, over it and in its own colours
    property alias front: front.data
    property alias buttons: row.data

    function mix(from: real, to: real): real {
        return from + (to - from) * shrink;
    }

    // as large as it can be, and never wider than its place
    readonly property real room: width - 2 * Spec.heroPadding - (row.width > 0 ? shrink * (row.width + Livery.spaceControls) : 0)
        - (ring ? Spec.gap : 0)
    readonly property int fitted: Math.max(Spec.heroNameLeast, Math.min(mix(size, Spec.heroNameSmall),
        title === "" ? size : room / (metrics.advanceWidth / Spec.heroName + (ring ? Spec.heroRing : 0))))

    Behavior on up { Morph {} }
    Accessible.role: Accessible.Heading
    Accessible.name: title || Pages.capital(Pages.open)

    implicitHeight: Math.round(mix(Spec.hero, Spec.heroSmall))
    radius: Livery.radiusCard
    color: Livery.bgGroup // the rows' own, so that its edge shows on the window

    // the window moves with it
    DragHandler {
        target: null
        onActiveChanged: if (active) QsWindow.window.startSystemMove()
    }

    // a light from the top right corner, wider than it is tall
    Shape {
        id: light
        readonly property real reach: Spec.heroLightWide * root.width
        readonly property real flat: Spec.heroLightTall * Spec.hero / reach
        width: root.width
        height: Spec.hero / flat
        visible: !root.pictured
        transform: Scale { yScale: light.flat }
        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: Spec.heroLightAt * light.width
                centerY: 0
                centerRadius: light.reach
                focalX: centerX
                focalY: 0
                GradientStop { position: 0; color: Livery.bgHover }
                GradientStop { position: Spec.heroMiddle; color: Livery.bgGroup }
                GradientStop { position: 1; color: Livery.bgGroup }
            }
            PathRectangle { width: light.width; height: light.height }
        }
    }
    Item {
        id: back
        anchors.fill: parent
    }
    Rectangle {
        anchors.fill: parent
        visible: root.pictured
        rotation: root.raised ? 180 : 0
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(Dark.bgGround, Spec.heroShadeTop) }
            GradientStop { position: Spec.heroMiddle; color: Qt.alpha(Dark.bgGround, Spec.heroShadeMiddle) }
            GradientStop { position: 1; color: Qt.alpha(Dark.bgGroup, Spec.heroShadeBottom) }
        }
    }
    Item {
        id: body
        anchors.fill: parent
    }
    Item {
        id: front
        anchors.fill: parent
    }

    component Small: Label {
        type: Livery.typeLabelPointer
        font.letterSpacing: 0
        color: root.ink.textBody
        opacity: root.rest
        visible: opacity > 0 && text !== ""
    }

    Small {
        x: Spec.heroPadding
        y: Spec.heroLabelTop
        width: root.width - 2 * x
        elide: Text.ElideRight
        text: root.label
    }

    TextMetrics {
        id: metrics
        font.family: name.font.family
        font.weight: name.font.weight
        font.pixelSize: Spec.heroName
        font.letterSpacing: name.type.tracking * Spec.heroName
        text: root.title
    }
    Ring {
        id: ring
        x: Spec.heroPadding
        anchors.verticalCenter: name.verticalCenter
        implicitWidth: Math.round(root.fitted * Spec.heroRing)
        border.width: Math.round(root.fitted * Spec.heroRingLine)
        flag: root.ring ?? root.ink.textPrimary
        visible: root.ring !== null
    }
    Label {
        id: name
        // the letters start where the small ones do, not their box
        x: Spec.heroPadding + (ring.visible ? ring.width + Spec.gap : 0) - Math.round(root.fitted * Spec.heroBearing)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.mix(root.rise, Spec.heroRiseSmall))
        width: root.width - x - Spec.heroPadding - (row.width > 0 ? root.shrink * (row.width + Livery.spaceControls) : 0)
        type: Object.assign({}, Livery.typeDisplayLPointer, { size: root.fitted })
        color: root.titleColor
        elide: Text.ElideRight
        text: root.title
        visible: text !== ""
    }

    Small {
        id: caption
        anchors.left: parent.left
        anchors.right: row.left
        anchors.leftMargin: Spec.heroPadding
        anchors.rightMargin: Livery.spaceControls
        anchors.verticalCenter: row.verticalCenter
        elide: Text.ElideRight
        text: root.caption
    }
    Small {
        anchors.verticalCenter: row.verticalCenter
        x: (root.width - width) / 2
        visible: text !== "" && opacity > 0 && x > caption.x + caption.implicitWidth + Spec.gap && x + width + Spec.gap < row.x
        text: root.aside
    }
    Row {
        id: row
        anchors.right: parent.right
        anchors.rightMargin: Spec.heroPadding
        y: Spec.heroBottom + (1 - root.up) * (root.height - height - 2 * Spec.heroBottom)
        height: Livery.sizeHeightDefault
        spacing: Livery.spaceIconLabel
    }
}
