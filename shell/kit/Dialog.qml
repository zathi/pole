import QtQuick
import qs

// A question with two answers and nothing else. The answer says what will
// happen, never OK. The keyboard starts on the way out.
Modal {
    id: root

    property string question
    property string text
    property string answer
    property string wayOut: "Cancel"
    property bool working: false // the answer is running

    signal answered

    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - height) / 2)
    width: Math.max(Spec.dialogWidth, implicitWidth)
    padding: Spec.dialogPadding
    onOpened: out.forceActiveFocus(Qt.PopupFocusReason)

    enter: Transition { Morph { property: "opacity"; from: 0; to: 1 } }
    exit: Transition { Morph { property: "opacity"; from: 1; to: 0 } }

    background: Surface { elevation: Livery.elevationOverlay }

    contentItem: Column {
        spacing: Spec.dialogGap

        Label {
            width: parent.width
            type: Livery.typeSectionPointer
            font.pixelSize: Spec.dialogTitle * grow
            wrapMode: Text.WordWrap
            text: root.question
        }
        Label {
            width: parent.width
            color: root.look.textSecondary
            wrapMode: Text.WordWrap
            text: root.text
            visible: text !== ""
        }
        Row {
            anchors.right: parent.right
            spacing: Spec.fieldGap

            Keycap {
                anchors.verticalCenter: parent.verticalCenter
                text: "Esc"
            }
            Button {
                id: out
                text: root.wayOut
                onClicked: root.close()
            }
            Button {
                kind: "primary"
                text: root.answer
                key: activeFocus ? "↵" : "" // only a key that works right now
                loading: root.working
                onClicked: root.answered()
            }
        }
    }
}
