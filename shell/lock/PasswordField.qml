import QtQuick
import QtQuick.Effects
import qs
import qs.kit
import qs.lock

// The password, as dots. A wrong one locks up: the dots flash, slide a little,
// leave a smudge and clear. Nothing shakes.
FocusScope {
    id: root

    required property QtObject auth
    property string verb: "unlock"
    property var first: null // see LockScreen
    readonly property bool failed: auth.problem !== "" && auth.typed === ""
    readonly property int dots: auth.typed.length > 0 ? auth.typed.length
        : auth.checking || auth.open || lockUp.running ? auth.shown : 0

    // the keys come here, whichever button had them; more is what was typed there
    function take(more: string): void {
        input.forceActiveFocus();
        if (more !== "" && !input.readOnly) {
            auth.problem = "";
            auth.typed += more;
        }
    }

    implicitWidth: Spec.fieldWidth
    implicitHeight: Spec.fieldHeight

    Rectangle {
        id: box
        anchors.fill: parent
        radius: Livery.radiusControlL
        color: hover.hovered && !input.activeFocus ? Look.lock.bgHover : Look.lock.bgControl
        border.width: root.failed ? Spec.errorLine : 0
        border.color: Look.lock.signalCritical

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
            on: input.activeFocus && Modality.keys && !input.readOnly
            around: box.radius
        }
    }

    // it takes the keys; what shows is the dots
    TextInput {
        id: input
        anchors.fill: parent
        focus: true
        activeFocusOnTab: true
        opacity: 0
        echoMode: TextInput.Password
        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
        readOnly: root.auth.checking || root.auth.open
        Accessible.role: Accessible.EditableText
        Accessible.name: "password"
        Accessible.passwordEdit: true
        Accessible.description: root.auth.problem
        onTextEdited: {
            lockUp.complete();
            root.auth.problem = "";
            root.auth.typed = text;
        }
        // always at the end: there is no text to see where else it would be
        onCursorPositionChanged: cursorPosition = length
        onSelectedTextChanged: if (selectedText !== "") deselect()
        onAccepted: root.auth.submit()
        Keys.onPressed: event => {
            Modality.keys = true;
            Caps.follow(event);
            event.accepted = root.first?.(event) ?? false;
        }
    }
    // one password, on every screen
    Binding {
        input.text: root.auth.typed
    }

    Item {
        id: inside
        anchors.fill: parent
        anchors.leftMargin: Spec.fieldPadding
        anchors.rightMargin: Spec.submitInset + Spec.submit + Livery.spaceIconLabel
            + (caps.visible ? caps.width + Livery.spaceIconLabel : 0)

        Label {
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeBodyTouch
            color: Look.lock.textTertiary
            text: root.auth.question.toLowerCase() || "password"
            visible: root.dots === 0
        }
        RectangularShadow {
            id: smudge
            width: Math.min(row.width, inside.width)
            height: Spec.smudgeHeight
            anchors.verticalCenter: parent.verticalCenter
            radius: height / 2
            blur: Spec.smudgeBlur
            color: Look.lock.textBody
            opacity: 0
        }
        Item {
            anchors.fill: parent
            clip: row.width > width

            Row {
                id: row
                property real slid: 0
                property real glare: 0

                // the end stays in sight
                x: slid + Math.min(0, inside.width - width - Livery.spaceIconLabel)
                anchors.verticalCenter: parent.verticalCenter
                spacing: Spec.dotGap
                layer.enabled: glare > 0
                layer.effect: MultiEffect { brightness: row.glare }

                Repeater {
                    model: root.dots

                    Rectangle {
                        width: Spec.dot
                        height: width
                        radius: width / 2
                        color: Look.lock.textPrimary
                    }
                }
            }
            Caret {
                x: root.dots > 0 ? row.x + row.width + Spec.dotGap / 2 : 0
                anchors.verticalCenter: parent.verticalCenter
                visible: input.activeFocus && !input.readOnly && !lockUp.running
            }
        }
    }
    Keycap {
        id: caps
        anchors.right: submit.left
        anchors.rightMargin: Livery.spaceIconLabel
        anchors.verticalCenter: parent.verticalCenter
        text: "caps"
        visible: Caps.on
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
        Accessible.name: root.verb
        onClicked: {
            input.forceActiveFocus();
            root.auth.submit();
        }
    }

    Connections {
        target: root.auth
        function onRefused(): void {
            if (!Motion.reduced)
                lockUp.restart();
        }
    }
    ParallelAnimation {
        id: lockUp
        onStopped: {
            row.slid = row.glare = smudge.opacity = 0;
            row.opacity = 1;
        }

        SequentialAnimation {
            ParallelAnimation {
                Morph { target: row; property: "slid"; to: Spec.slide; duration: Spec.lockUp }
                NumberAnimation { target: row; property: "glare"; to: Spec.flash; duration: Spec.lockUp }
                NumberAnimation { target: smudge; property: "opacity"; to: Spec.smudgeOpacity; duration: Spec.lockUp }
            }
            NumberAnimation { target: row; property: "glare"; to: 0; duration: Spec.recover }
            ParallelAnimation {
                NumberAnimation { target: row; property: "opacity"; to: 0; duration: Spec.clear }
                NumberAnimation { target: smudge; property: "opacity"; to: 0; duration: Spec.clear }
            }
        }
    }
}
