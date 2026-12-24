import QtQuick
import qs

// A card born at an edge of the screen: its right side stays, and it opens to the left.
// Its parent puts its right side in place. What is on it has its final size and only fades.
Item {
    id: root

    property real full // its width when open
    property real radius: Livery.radiusCard
    property var elevation: Livery.elevationFloating
    property color edge: "transparent" // the light it is, before it opens
    property bool ring: false // one leaves the edge as it comes
    default property alias content: inside.data
    readonly property bool moving: opens.running || shows.running

    property real grown: 0
    property real shown: 0
    property real rung: 1

    signal closed()

    // from where it is; what is on it comes after the edge
    function open(wait = 0): void {
        const fresh = grown === 0;
        turn(1, fresh ? wait : 0, 1, fresh ? wait + Spec.lead : 0);
        if (fresh && ring) {
            rung = 0;
            rings.restart();
        }
    }
    function close(): void {
        turn(0, Spec.edgeWait, 0, 0);
    }
    function turn(size: int, sizeWait: int, content: int, contentWait: int): void {
        opens.stop();
        shows.stop();
        openWait.duration = Motion.ms(sizeWait);
        showWait.duration = Motion.ms(contentWait);
        opening.to = size;
        fade.to = content;
        fade.duration = content ? Motion.fade : Motion.delay;
        opens.start();
        shows.start();
    }

    visible: grown > 0 || opens.running
    implicitWidth: full
    width: Spec.edge + (full - Spec.edge) * grown

    SequentialAnimation {
        id: opens
        onFinished: if (root.grown === 0) root.closed()
        PauseAnimation { id: openWait }
        Morph { id: opening; target: root; property: "grown" }
    }
    SequentialAnimation {
        id: shows
        PauseAnimation { id: showWait }
        Morph { id: fade; target: root; property: "shown" }
    }
    Morph { id: rings; target: root; property: "rung"; to: 1; duration: Motion.ms(Spec.ringOut) }

    Rectangle {
        anchors.right: parent.right
        width: Spec.edge
        height: parent.height
        radius: Math.min(root.radius, width / 2)
        color: "transparent"
        border.width: Spec.line
        border.color: root.edge
        opacity: Spec.ringOutOpacity * (1 - root.rung)
        visible: root.rung < 1
        transform: Scale {
            origin.x: Spec.edge / 2
            origin.y: root.height / 2
            xScale: 1 + Spec.ringOutAcross * root.rung
            yScale: 1 + Spec.ringOutAlong * root.rung
        }
    }
    Elevation {
        anchors.fill: parent
        elevation: root.elevation
        radius: ground.radius
    }
    Ground {
        id: ground
        anchors.fill: parent
        radius: Math.min(root.radius, width / 2)
    }
    Rectangle {
        anchors.fill: parent
        radius: ground.radius
        color: root.edge
        visible: root.grown < Spec.edgeLit
    }
    Item {
        anchors.fill: parent
        // the cut is straight: a little inside, so that nothing passes the round corners
        anchors.leftMargin: clip ? ground.radius * (1 - Math.SQRT1_2) : 0
        clip: root.grown < 1

        Item {
            id: inside
            anchors.right: parent.right
            width: root.full
            height: parent.height
            opacity: root.shown
            visible: opacity > 0
        }
    }
}
