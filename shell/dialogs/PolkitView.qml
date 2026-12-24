import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.dialogs

// What the island shows while an administrator's password is needed.
FocusScope {
    id: root

    required property var polkit
    // The details are open: by themselves where the sentence leaves out what you should
    // know, or the command is long; after that as you say.
    property var chosen: undefined
    readonly property bool told: chosen ?? (polkit.ask.odd || polkit.ask.text !== polkit.ask.whole && head.lines > Spec.sentence)

    focus: true
    implicitHeight: column.implicitHeight + 2 * Spec.padding

    Connections {
        target: root.polkit
        function onTurnChanged(): void {
            field.clear();
            field.forceActiveFocus();
            root.chosen = undefined;
        }
    }

    Column {
        id: column
        x: Spec.padding
        y: Spec.padding
        width: parent.width - 2 * Spec.padding
        spacing: Spec.gap

        Head {
            id: head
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
            placeholder: root.polkit.prompt.replace(/:\s*$/, "") || "Password"
            onSent: text => root.polkit.answer(text)
        }
        Item {
            width: parent.width
            height: Math.max(cancel.height, words.height)

            Button {
                id: more
                anchors.verticalCenter: parent.verticalCenter
                kind: "ghost"
                text: "Details"
                open: root.told
                Accessible.checkable: true
                Accessible.checked: root.told
                onClicked: {
                    root.chosen = !root.told;
                    if (!Modality.keys)
                        field.forceActiveFocus(); // after a click you go on typing
                }
            }
            Point {
                anchors.right: words.left
                anchors.rightMargin: Kit.Spec.fieldLabelGap
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: Kit.Spec.fieldPoint
                implicitHeight: Kit.Spec.fieldPoint
                flag: Livery.signalCaution
                visible: root.polkit.problem !== ""
            }
            Label {
                id: words
                x: more.width + Livery.spaceControls + (root.polkit.problem !== "" ? Kit.Spec.fieldPoint + Kit.Spec.fieldLabelGap : 0)
                anchors.verticalCenter: parent.verticalCenter
                width: cancel.x - Livery.spaceControls - x
                wrapMode: Text.Wrap
                color: root.polkit.problem !== "" ? Livery.textBody : Livery.textSecondary
                text: root.polkit.problem || (root.polkit.finger ? "Or touch the fingerprint reader" : "")
                visible: text !== ""
            }
            Button {
                id: cancel
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "Cancel"
                key: "Esc"
                onClicked: root.polkit.cancel()
            }
        }
        // what exactly asks, by which rule, and whose password it takes
        Column {
            width: parent.width
            spacing: Livery.spaceControls
            visible: root.told

            Rectangle {
                width: parent.width
                height: Kit.Spec.line
                color: Livery.lineSubtle
            }
            Repeater {
                model: [root.polkit.ask.whole, root.polkit.ask.action, `Password of ${root.polkit.ask.who}`]

                Label {
                    required property string modelData
                    width: parent.width
                    wrapMode: Text.Wrap
                    font.family: Livery.typeLabelPointer.family
                    color: Livery.textSecondary
                    text: modelData
                }
            }
        }
    }
}
