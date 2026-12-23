import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.dialogs

// What the island shows while an administrator's password is needed.
FocusScope {
    id: root

    required property var polkit

    focus: true
    implicitHeight: column.implicitHeight + 2 * Spec.padding

    Connections {
        target: root.polkit
        function onTurnChanged(): void {
            field.clear();
            field.forceActiveFocus();
        }
    }

    Column {
        id: column
        x: Spec.padding
        y: Spec.padding
        width: parent.width - 2 * Spec.padding
        spacing: Spec.gap

        Head {
            width: parent.width
            icon: "permission"
            title: `${root.polkit.ask.name} needs your password`
            text: root.polkit.ask.text
        }
        SecretField {
            id: field
            width: parent.width
            focus: true
            checking: root.polkit.checking
            ready: root.polkit.prompt !== ""
            shows: root.polkit.visible
            placeholder: root.polkit.prompt.replace(/:\s*$/, "").toLowerCase() || "password"
            onSent: text => root.polkit.answer(text)
        }
        Item {
            width: parent.width
            height: cancel.height

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Kit.Spec.fieldLabelGap

                Point {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: Kit.Spec.fieldPoint
                    implicitHeight: Kit.Spec.fieldPoint
                    flag: Livery.signalCaution
                    visible: root.polkit.problem !== ""
                }
                Label {
                    width: Math.min(implicitWidth, column.width - keys.width - Livery.spacePanel)
                    elide: Text.ElideRight
                    type: Livery.typeCaptionPointer
                    color: root.polkit.problem !== "" ? Livery.textBody : Livery.textTertiary
                    text: root.polkit.problem || (root.polkit.finger ? "or touch the fingerprint reader" : "")
                }
            }
            Row {
                id: keys
                anchors.right: parent.right
                spacing: Livery.spaceControls

                KeyHint {
                    anchors.verticalCenter: parent.verticalCenter
                    keys: ["↵"]
                    text: "allow"
                    visible: field.typing
                }
                Button {
                    id: cancel
                    text: "cancel"
                    key: "esc"
                    onClicked: root.polkit.cancel()
                }
            }
        }
        Rectangle {
            width: parent.width
            height: Kit.Spec.line
            color: Livery.lineSubtle
        }
        // which rule asks, and whose password it takes
        Item {
            width: parent.width
            height: who.height

            Label {
                width: parent.width - who.width - Livery.spacePanel
                elide: Text.ElideMiddle
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Livery.textTertiary
                text: root.polkit.ask.action
            }
            Label {
                id: who
                anchors.right: parent.right
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Livery.textTertiary
                text: root.polkit.ask.who
            }
        }
    }
}
