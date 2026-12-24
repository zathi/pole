import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.pills

// The black shape of a bottom pill. It floats, or hangs from the edge with ears
// when the island is a notch, and slides out of the screen when it is not up. It can have
// the light of a tile while it floats: hanging, it is part of the edge, and black.
Item {
    id: root

    property int side: Qt.AlignHCenter // or AlignLeft, AlignRight: the corner it belongs to
    property bool up: true
    property bool used: true // false: there is none, hidden or not
    property bool hanging: false
    property bool outlined: true
    property bool turning: false // the shelf itself was turned on or off
    property bool lit: false // the light of a tile, in place of black
    property var ink: Livery // its colours; the settings' banner has those of a theme not saved yet
    property alias cut: body.clip // nothing shows outside the shape while it grows
    default property alias content: body.data

    // the pill and the gap to the edge, so the pointer can rest against the screen
    readonly property alias touch: around

    property real hang: hanging ? 1 : 0
    property real rise: 0 // 0 is out of the screen
    readonly property real beside: Spec.edge * (1 - hang)
    readonly property real under: beside
    readonly property real ear: Spec.ear * hang

    function between(floats: real, hangs: real): real {
        return floats + (hangs - floats) * hang;
    }
    function move(): void {
        slide.stop();
        const middle = side === Qt.AlignHCenter;
        lag.duration = !turning ? 0 : up ? middle ? Motion.ms(Spec.turnLag) : Motion.delay
            : middle ? Motion.ms(Spec.turnLag) : 0;
        rising.to = up ? 1 : 0;
        rising.duration = up || turning ? Motion.morph : Motion.fade;
        slide.start();
    }

    // later in the same turn: whoever sets up may set turning after it
    onUpChanged: Qt.callLater(move)
    Component.onCompleted: move()

    width: Math.ceil(implicitWidth) // a whole pixel, or the ear beside it shows a line
    height: implicitHeight
    x: side === Qt.AlignLeft ? beside
        : side === Qt.AlignRight ? parent.width - width - beside : Math.round((parent.width - width) / 2)
    y: parent.height - height - under + (1 - rise) * (height + under + ear)
    visible: rise > 0

    Behavior on hang { Morph {} }
    SequentialAnimation {
        id: slide
        PauseAnimation { id: lag }
        Morph { id: rising; target: root; property: "rise" }
    }

    Item {
        id: around
        x: root.side === Qt.AlignLeft ? -root.beside : 0
        width: root.width + (root.side === Qt.AlignHCenter ? 0 : root.beside)
        height: root.height + root.under
    }
    Elevation {
        anchors.fill: parent
        radius: height / 2
        elevation: Kit.Spec.floating(root.ink).filter(layer => layer.blur > 0) // its line is inside
        opacity: light.opacity
        visible: light.visible
    }
    Rectangle {
        id: shape
        anchors.fill: parent
        color: root.ink.bgFloat
        topLeftRadius: root.between(height / 2, root.side === Qt.AlignLeft ? 0 : height / 2)
        topRightRadius: root.between(height / 2, root.side === Qt.AlignRight ? 0 : height / 2)
        bottomLeftRadius: root.between(height / 2, 0)
        bottomRightRadius: root.between(height / 2, 0)
    }
    Ground {
        id: light
        anchors.fill: parent
        look: root.ink
        topLeftRadius: shape.topLeftRadius
        topRightRadius: shape.topRightRadius
        bottomLeftRadius: shape.bottomLeftRadius
        bottomRightRadius: shape.bottomRightRadius
        opacity: 1 - root.hang
        visible: root.lit && opacity > 0
    }

    // inside the shape, so a pill with it is as tall as one without
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: "transparent"
        border.width: Spec.hairline
        border.color: root.ink.lineHairline
        opacity: 1 - root.hang
        visible: root.outlined
    }

    // one on each side that is free; in a corner, one on the edge above instead
    Ear {
        ink: root.ink
        width: root.ear
        height: root.ear
        x: root.side === Qt.AlignRight ? root.width - width : root.width
        y: root.side === Qt.AlignRight ? -height : root.height - height
        mirrored: root.side === Qt.AlignRight
    }
    Ear {
        ink: root.ink
        width: root.ear
        height: root.ear
        x: root.side === Qt.AlignLeft ? 0 : -width
        y: root.side === Qt.AlignLeft ? -height : root.height - height
        mirrored: root.side !== Qt.AlignLeft
    }

    Item {
        id: body
        anchors.fill: parent
        // it shows in the last third of the way
        opacity: root.turning ? Math.max(0, 3 * root.rise - 2) : 1
    }
}
