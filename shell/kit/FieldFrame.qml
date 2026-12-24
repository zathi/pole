import QtQuick
import Quickshell
import qs

// Around every kind of input: its name above, always there, the box, and one
// line of help below that an error replaces.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property string label
    property bool optional: false
    property string help
    property string problem // how to fix it, one sentence
    property string counter // mono, on the right of the help
    property bool readOnly: false
    property bool ringed: false
    property bool hovered: false
    property bool held: false
    property real boxHeight: Livery.sizeHeightField
    readonly property alias box: box
    default property alias content: box.data

    readonly property bool below: help !== "" || problem !== "" || counter !== ""

    implicitWidth: Spec.sliderWidth
    implicitHeight: box.y + boxHeight + (below ? Spec.fieldLabelGap + line.height : 0)

    Label {
        id: name
        type: Livery.typeBodyPointer
        color: root.enabled ? root.look.textTertiary : root.look.textDisabled
        text: root.label
        visible: text !== ""
    }
    Label {
        anchors.right: parent.right
        type: Livery.typeBodyPointer
        color: root.look.textTertiary
        text: "Optional"
        visible: root.optional
    }

    Rectangle {
        id: box
        y: root.label === "" ? 0 : name.height + Spec.fieldLabelGap
        width: parent.width
        height: root.boxHeight
        radius: Livery.radiusControl
        color: root.readOnly ? "transparent" : root.held ? root.look.bgGroup : root.hovered ? root.look.bgHover : root.look.bgControl
        // on the light of a tile its colour is the ground's, and the line tells it apart
        border.width: root.readOnly || root.problem !== "" || Look.lit(root.look) ? Spec.line : 0
        border.color: root.problem !== "" ? root.look.signalCaution : root.readOnly ? root.look.lineDefault : root.look.lineHairline

        FocusRing {
            on: root.ringed
            around: box.radius
        }
    }

    Row {
        id: line
        y: box.y + box.height + Spec.fieldLabelGap
        spacing: Spec.fieldLabelGap
        visible: root.below

        Point {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Spec.fieldPoint
            implicitHeight: Spec.fieldPoint
            flag: root.look.signalCaution
            visible: root.problem !== ""
        }
        Label {
            type: Livery.typeBodyPointer
            color: root.problem !== "" ? root.look.textBody : root.look.textSecondary
            text: root.problem || root.help
        }
    }
    Label {
        anchors.right: parent.right
        y: line.y
        type: Livery.typeLabelPointer
        font.letterSpacing: 0
        color: root.look.textTertiary
        text: root.counter
        visible: text !== ""
    }
}
