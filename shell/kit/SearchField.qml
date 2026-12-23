import QtQuick
import Quickshell
import qs

// Finds as you type. The keycap is the key that focuses it, Esc while typing.
// Esc clears it.
FocusScope {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property alias text: input.text
    property alias input: input
    property string placeholder: "Search"
    property bool slash: true // "/" focuses it, outside text fields
    property bool loading: false
    property string demo: "" // gallery only

    signal edited

    implicitWidth: Spec.sliderWidth
    implicitHeight: Livery.sizeHeightField

    Shortcut {
        sequence: "/"
        enabled: root.slash && root.enabled && root.visible && !input.activeFocus
        onActivated: {
            Modality.keys = true;
            input.forceActiveFocus(Qt.ShortcutFocusReason);
        }
    }

    FieldFrame {
        anchors.fill: parent
        ringed: root.demo === "focus" || (input.activeFocus && Modality.keys)
        hovered: root.demo === "hover" || (root.enabled && hover.hovered && !input.activeFocus)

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

        Icon {
            id: glass
            x: Spec.fieldPadding
            anchors.verticalCenter: parent.verticalCenter
            name: "search"
            color: root.enabled ? root.look.textTertiary : root.look.textDisabled
        }
        Label {
            anchors.left: input.left
            anchors.right: input.right
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
            color: !root.enabled ? root.look.textDisabled : hover.hovered || root.demo !== "" ? root.look.textPrimary : root.look.textTertiary
            text: root.placeholder
            visible: input.text === ""
        }
        TextInput {
            id: input
            anchors.left: glass.right
            anchors.right: tail.left
            anchors.margins: Spec.fieldGap
            anchors.verticalCenter: parent.verticalCenter
            focus: true
            activeFocusOnTab: true
            clip: true
            selectByMouse: true
            color: root.enabled ? root.look.textPrimary : root.look.textDisabled
            font.family: Livery.typeBodyPointer.family
            font.pixelSize: Livery.typeBodyPointer.size * TextSize.of(QsWindow.window)
            selectionColor: root.look.lineDefault
            selectedTextColor: root.look.textPrimary
            cursorDelegate: Caret {}
            Accessible.role: Accessible.EditableText
            Accessible.name: root.placeholder
            onTextChanged: root.edited()
            Keys.onEscapePressed: event => {
                event.accepted = text !== "";
                clear();
            }
            Keys.onPressed: event => {
                Modality.keys = true;
                event.accepted = false;
            }
        }
        Row {
            id: tail
            anchors.right: parent.right
            anchors.rightMargin: Spec.fieldPadding
            anchors.verticalCenter: parent.verticalCenter
            spacing: Livery.spaceIconLabel

            Loading {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.loading
            }
            Keycap {
                enabled: root.enabled
                text: input.activeFocus && input.text !== "" ? "Esc" : "/"
                visible: text === "Esc" || (root.slash && !input.activeFocus)
            }
        }
    }
}
