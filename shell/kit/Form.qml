import QtQuick
import Quickshell
import qs

// The fields of a page that needs Save. save() checks every one; with problems
// left, a line on top names them and the keyboard goes to the first.
Column {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property list<Item> fields // Field, Textarea or DateField
    property bool asked: false
    readonly property var wrong: asked ? fields.filter(f => f.problem !== "") : []

    signal saved // every field is right

    function save(): void {
        asked = true;
        const bad = fields.filter(f => !f.verify());
        if (bad.length > 0)
            bad[0].forceActiveFocus(Qt.OtherFocusReason);
        else
            saved();
    }

    spacing: Livery.spaceControls

    Rectangle {
        width: parent.width
        height: Spec.summaryHeight
        radius: Livery.radiusControlL
        color: root.look.bgGroup
        visible: root.wrong.length > 0

        Point {
            id: point
            x: Spec.buttonPadding
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Spec.fieldPoint
            implicitHeight: Spec.fieldPoint
            flag: root.look.signalCaution
        }
        Label {
            anchors.left: point.right
            anchors.leftMargin: Spec.fieldGap
            anchors.verticalCenter: parent.verticalCenter
            text: root.wrong.length === 1 ? "1 field needs a look" : `${root.wrong.length} fields need a look`
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: Spec.buttonPadding
            anchors.verticalCenter: parent.verticalCenter
            spacing: Spec.fieldGap

            Repeater {
                model: root.wrong

                Link {
                    required property var modelData
                    text: modelData.label
                    onClicked: modelData.forceActiveFocus(Qt.OtherFocusReason)
                }
            }
        }
    }
}
