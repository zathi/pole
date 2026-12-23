import QtQuick
import qs

// Pick one of five or more. Enter or down opens it on the current item.
Control {
    id: root

    property var model: []
    property int current: 0
    property alias label: frame.label
    property alias help: frame.help
    property alias problem: frame.problem
    property string empty: "Nothing to pick"

    signal chosen(int index)

    implicitWidth: frame.implicitWidth
    implicitHeight: frame.implicitHeight
    focused: false // the ring goes around the box, not the label
    keys: [Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space, Qt.Key_Down]
    Accessible.role: Accessible.ComboBox
    Accessible.name: label
    onClicked: menu.opened ? menu.close() : menu.open()

    FieldFrame {
        id: frame
        anchors.fill: parent
        problem: root.error ? " " : ""
        ringed: root.activeFocus && Modality.keys
        hovered: root.hovered
        held: root.held

        Label {
            x: Spec.fieldPadding
            width: parent.width - 2 * x - chevron.width - Livery.spaceIconLabel
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            color: root.enabled ? root.look.textPrimary : root.look.textDisabled
            text: root.model[root.current] ?? ""
            visible: !root.loading
        }
        Icon {
            id: chevron
            anchors.right: parent.right
            anchors.rightMargin: Spec.fieldPadding
            anchors.verticalCenter: parent.verticalCenter
            name: "down"
            size: Spec.iconSmall
            line: Spec.boxTickLine
            color: root.enabled ? root.look.textTertiary : root.look.textDisabled
        }
        Loading {
            anchors.centerIn: parent
            visible: root.loading
        }
        Menu {
            id: menu
            width: parent.width
            model: root.model
            current: root.current
            empty: root.empty
            onChosen: i => root.chosen(i)
        }
    }
}
