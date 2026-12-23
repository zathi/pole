import QtQuick
import qs

// Can't be undone. The first press arms it for three seconds; then hold until it
// fills. Let go early and nothing happens.
Control {
    id: root

    property string text // at rest: "Delete"
    property string verb: text.charAt(0).toLowerCase() + text.slice(1) // "Hold to <verb>"
    property bool armed: false
    property real progress: 0 // of the hold
    property real remaining: 0 // of the armed time
    readonly property bool holding: hold.running
    property bool spent: false // the press that confirmed it is still down

    signal confirmed

    function disarm(): void {
        hold.stop();
        armed = false;
        progress = 0;
    }

    implicitWidth: Math.max(armedText.implicitWidth, label.implicitWidth) + 2 * Spec.buttonPadding
    implicitHeight: Livery.sizeHeightDefault
    Accessible.role: Accessible.Button
    Accessible.name: label.text

    onHeldChanged: {
        if (demo !== "")
            return;
        if (held)
            spent = false;
        if (!held) {
            hold.stop();
            progress = 0;
        } else if (armed) {
            hold.restart();
        }
    }
    // the press that arms it must end before a hold counts
    onClicked: if (!armed && !spent) { armed = true; expire.restart(); }
    onActiveFocusChanged: if (!activeFocus) disarm()

    // timers, not movement: they run with reduced motion too
    NumberAnimation {
        id: hold
        target: root
        property: "progress"
        from: 0
        to: 1
        duration: Livery.durationHold
        onFinished: {
            root.disarm();
            root.spent = true;
            root.confirmed();
        }
    }
    NumberAnimation {
        id: expire
        target: root
        property: "remaining"
        from: 1
        to: 0
        duration: Livery.durationArmed
        paused: running && root.holding
        onFinished: root.armed = false
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.armed || root.held ? root.look.bgDanger : root.hovered ? root.look.bgHover : root.look.bgDanger
    }
    Item {
        width: parent.width * root.progress
        height: parent.height
        clip: true

        Rectangle {
            width: root.width
            height: root.height
            radius: root.radius
            color: Qt.alpha(root.look.signalCritical, Spec.holdOpacity)
        }
        Rectangle {
            anchors.right: parent.right
            width: Spec.holdEdge
            height: parent.height
            color: root.look.signalCritical
        }
    }
    Label {
        id: label
        anchors.centerIn: parent
        type: Livery.typeCaptionPointer
        font.weight: Spec.partWeight
        // livery: never red text on a hover surface
        color: !root.enabled ? root.look.textDisabled : root.hovered && !root.armed && !root.held ? root.look.textPrimary : root.look.textDanger
        text: root.armed ? armedText.text : root.text
    }
    TextMetrics {
        id: metrics
        font: label.font
        text: armedText.text
    }
    QtObject {
        id: armedText
        readonly property string text: "Hold to " + root.verb
        readonly property real implicitWidth: Math.ceil(metrics.advanceWidth)
    }
}
