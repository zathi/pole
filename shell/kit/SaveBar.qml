import QtQuick
import Quickshell
import qs

// Changes wait here, in one floating bar. Save is never disabled for errors:
// pressing it is how you find out what is left.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property int changes: 0
    property bool saving: false

    signal saved
    signal discarded

    implicitWidth: Spec.dialogWidth
    implicitHeight: Spec.saveBarHeight
    visible: saving || changes > 0

    Surface {
        anchors.fill: parent
        radius: Livery.radiusControlL
        color: root.look.bgFloat
    }
    Row {
        x: Spec.buttonPadding
        anchors.verticalCenter: parent.verticalCenter
        spacing: Spec.fieldGap

        Point {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Spec.fieldPoint
            implicitHeight: Spec.fieldPoint
            visible: !root.saving
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: root.saving ? "saving" : root.changes === 1 ? "1 unsaved change" : `${root.changes} unsaved changes`
        }
        Loading {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.saving
        }
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: Spec.saveBarPadding
        anchors.verticalCenter: parent.verticalCenter

        Button {
            kind: "ghost"
            text: "discard"
            visible: !root.saving
            onClicked: root.discarded()
        }
        Button {
            kind: "primary"
            text: "save"
            key: activeFocus ? "↵" : ""
            enabled: !root.saving
            onClicked: root.saved()
        }
    }
}
