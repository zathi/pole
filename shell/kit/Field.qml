import QtQuick
import Quickshell
import qs

// One line of text in. rule is a function: the text in, how to fix it out, or "".
FocusScope {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property alias label: frame.label
    property alias help: frame.help
    property alias optional: frame.optional
    property alias text: input.text
    property alias readOnly: input.readOnly
    property alias echoMode: input.echoMode
    property alias input: input
    property alias rule: check.rule
    property alias problem: check.problem
    property bool mono: readOnly
    property bool checking: false // a server is looking; it stays editable
    property bool loading: false // no value yet
    property string demo: "" // gallery only
    default property alias trailing: extra.data

    signal edited
    signal accepted

    function verify(): bool {
        return check.run(text);
    }

    implicitWidth: frame.implicitWidth
    implicitHeight: frame.implicitHeight
    activeFocusOnTab: false // the input is the stop

    Check { id: check }

    FieldFrame {
        id: frame
        anchors.fill: parent
        problem: check.problem
        readOnly: input.readOnly
        ringed: root.demo === "focus" || (input.activeFocus && Modality.keys)
        hovered: root.demo === "hover" || (root.enabled && !input.readOnly && hover.hovered && !input.activeFocus)

        HoverHandler {
            id: hover
            cursorShape: Qt.IBeamCursor
        }
        TapHandler {
            onPressedChanged: if (pressed) {
                Modality.keys = false;
                input.forceActiveFocus(Qt.MouseFocusReason);
            }
        }

        TextInput {
            id: input
            anchors.left: parent.left
            anchors.right: extra.left
            anchors.leftMargin: Spec.fieldPadding
            anchors.rightMargin: extra.width > 0 ? Livery.spaceIconLabel : 0
            anchors.verticalCenter: parent.verticalCenter
            focus: true
            activeFocusOnTab: true
            clip: true
            selectByMouse: true
            visible: !root.loading
            color: root.enabled ? root.look.textPrimary : root.look.textDisabled
            font.family: root.mono ? Livery.typeLabelPointer.family : Livery.typeBodyPointer.family
            font.pixelSize: (root.mono ? Spec.monoField : Livery.typeBodyPointer.size) * TextSize.of(QsWindow.window)
            selectionColor: root.look.lineDefault
            selectedTextColor: root.look.textPrimary
            cursorDelegate: Caret {}
            Accessible.role: Accessible.EditableText
            Accessible.name: root.label
            Accessible.description: check.problem || root.help
            onTextEdited: {
                check.typed(text);
                root.edited();
            }
            onActiveFocusChanged: if (!activeFocus) check.left(text)
            onAccepted: root.accepted()
            Keys.onPressed: event => {
                Modality.keys = true;
                event.accepted = false;
            }
        }
        Row {
            id: extra
            anchors.right: parent.right
            anchors.rightMargin: Spec.fieldPadding
            anchors.verticalCenter: parent.verticalCenter
            spacing: Livery.spaceIconLabel

            Loading {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.checking
            }
        }
        Loading {
            anchors.centerIn: parent
            visible: root.loading
        }
    }
}
