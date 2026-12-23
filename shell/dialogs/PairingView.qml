import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.dialogs

// What the island shows while a device wants to pair. It starts on "not now".
FocusScope {
    id: root

    required property var pairing
    readonly property string kind: pairing.kind
    readonly property bool known: pairing.device?.paired ?? false

    function start(): void {
        field.text = "";
        (kind === "type" ? field : no).forceActiveFocus();
    }

    focus: true
    implicitHeight: column.implicitHeight + 2 * Spec.padding
    Component.onCompleted: Qt.callLater(start)

    Connections {
        target: root.pairing
        function onTurnChanged(): void { root.start(); }
    }

    Column {
        id: column
        x: Spec.padding
        y: Spec.padding
        width: parent.width - 2 * Spec.padding
        spacing: Spec.gap

        Head {
            width: parent.width
            icon: "bluetooth"
            title: `${root.pairing.name} wants to ${root.kind === "allow" && root.known ? "connect" : "pair"}`
            text: root.kind === "confirm" ? "Check that it shows the same code"
                : root.kind === "show" ? "Type this code on it, then Enter"
                : root.kind === "type" ? "Type the code it shows, or the one in its manual" : ""
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            type: Livery.typeLabelPointer
            font.pixelSize: Spec.code
            font.letterSpacing: Spec.codeTracking * Spec.code
            lineHeight: Math.round(type.lineHeight * Spec.code)
            text: root.pairing.code.replace(/^(\d{3})(\d{3})$/, "$1 $2")
            visible: ["confirm", "show"].includes(root.kind)
        }
        Field {
            id: field
            width: parent.width
            mono: true
            visible: root.kind === "type"
            onAccepted: if (text !== "") root.pairing.answer(true, text)
        }
        Row {
            anchors.right: parent.right
            spacing: Kit.Spec.fieldGap

            Button {
                id: no
                focus: true
                text: root.kind === "show" ? "Cancel" : "Not now"
                key: "Esc"
                KeyNavigation.right: yes
                onClicked: root.pairing.answer(false, "")
            }
            Button {
                id: yes
                kind: "primary"
                text: root.kind === "allow" && root.known ? "Connect" : "Pair"
                key: activeFocus || field.input.activeFocus ? "↵" : ""
                visible: root.kind !== "show"
                enabled: root.kind !== "type" || field.text !== ""
                KeyNavigation.left: no
                onClicked: root.pairing.answer(true, field.text)
            }
        }
    }
}
