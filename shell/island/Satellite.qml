import QtQuick
import qs.kit
import qs.island

// A pill beside the island. It comes out from under the island's edge and goes
// back the same way; the edge that faces the island stays put while it grows.
Item {
    id: root

    required property Body body
    property int side: 1 // -1 left, 1 right
    property bool on: false
    property Satellite past: null // one on the same side, which stays next to the island
    property string flag: ""
    property alias content: inside.sourceComponent

    readonly property bool hovered: pointer.hovered && on

    signal pressed

    property real out: on ? 1 : 0
    property real wide: inside.item?.implicitWidth ?? 0
    // its size changes only while it is out: it arrives with the size it has
    Behavior on out { Morph {} }
    Behavior on wide { enabled: root.out > 0; Morph {} }

    readonly property real away: (Spec.gap + (Spec.gapHanging - Spec.gap) * body.hang) * out - Spec.tuck * (1 - out)

    width: wide * out
    height: Math.min(Spec.restHeight, body.height) // never seen below the island while that shrinks
    readonly property real over: past ? past.width + past.out * Spec.gap : 0
    x: side < 0 ? body.x - away - over - width : body.x + body.width + away + over
    y: body.y
    visible: out > 0

    Body {
        anchors.fill: parent
        hang: root.body.hang
        radius: Math.min(Spec.restRadius, width / 2, height / 2)
        flag: root.flag
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.pressed()
    }
    Item {
        anchors.fill: parent
        clip: true

        Loader {
            id: inside
            // it opens away from the island, so it stays with that edge
            x: root.side < 0 ? parent.width - width : 0
            width: root.wide
            height: parent.height
            active: root.out > 0 || root.on
            opacity: root.on && !change.running ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: root.on ? Motion.fade : Motion.delay } }
        }
    }
    Timer {
        id: change
        interval: Math.max(1, Motion.delay)
        running: false
    }
    onOnChanged: if (on) change.restart()

    HoverHandler { id: pointer }
}
