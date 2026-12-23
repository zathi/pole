import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.dialogs

// A password, as dots. The text is handed over once and the field is empty again.
FocusScope {
    id: root

    property bool checking: false
    property bool ready: true // someone waits for the answer
    property bool shows: false // it is no secret
    property string placeholder
    readonly property bool typing: input.activeFocus

    signal sent(string text)

    function clear(): void {
        input.clear();
    }
    function send(): void {
        if (!ready || checking || input.text === "")
            return;
        const text = input.text;
        clear();
        sent(text);
    }

    implicitHeight: Spec.fieldHeight
    Component.onDestruction: clear()

    Rectangle {
        id: box
        anchors.fill: parent
        radius: Livery.radiusControlL
        color: hover.hovered && !input.activeFocus ? Livery.bgHover : Livery.bgControl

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
        FocusRing {
            on: input.activeFocus // always: the design draws it so
            around: box.radius
        }
    }

    Item {
        id: inside
        anchors.left: parent.left
        anchors.right: submit.left
        anchors.leftMargin: Spec.fieldPadding
        anchors.rightMargin: Livery.spaceIconLabel
        height: parent.height
        clip: true

        TextInput {
            id: input
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            focus: true
            activeFocusOnTab: true
            opacity: root.shows ? 1 : 0 // the dots below are what shows
            color: Livery.textPrimary
            font.family: Livery.typeBodyTouch.family
            font.pixelSize: Livery.typeBodyTouch.size
            echoMode: root.shows ? TextInput.Normal : TextInput.Password
            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
            readOnly: root.checking
            cursorDelegate: Caret {}
            Accessible.role: Accessible.EditableText
            Accessible.name: root.placeholder
            Accessible.passwordEdit: !root.shows
            // no text to see where else it would be
            onCursorPositionChanged: if (!root.shows) cursorPosition = length
            onSelectedTextChanged: if (!root.shows && selectedText !== "") deselect()
            onAccepted: root.send()
            Keys.onPressed: event => {
                Modality.keys = true;
                event.accepted = false;
            }
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeBodyTouch
            color: Livery.textTertiary
            text: root.placeholder
            visible: input.length === 0 && !root.checking
        }
        Loading {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.checking
        }
        Row {
            id: dots
            // the end stays in sight
            x: Math.min(0, inside.width - width - Livery.spaceIconLabel)
            anchors.verticalCenter: parent.verticalCenter
            spacing: Spec.dotGap
            visible: !root.shows

            Repeater {
                model: root.shows ? 0 : input.length

                Rectangle {
                    width: Spec.dot
                    height: width
                    radius: width / 2
                    color: Livery.textPrimary
                }
            }
        }
        Caret {
            x: input.length > 0 ? dots.x + dots.width + Spec.dotGap / 2 : 0
            anchors.verticalCenter: parent.verticalCenter
            visible: input.activeFocus && !root.shows && !root.checking
        }
    }
    Button {
        id: submit
        anchors.right: parent.right
        anchors.rightMargin: Spec.submitInset
        anchors.verticalCenter: parent.verticalCenter
        kind: "primary"
        icon: "next"
        size: Spec.submit
        radius: size / 2
        Accessible.name: "Allow"
        onClicked: {
            input.forceActiveFocus();
            root.send();
        }
    }
}
