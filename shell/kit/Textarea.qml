import QtQuick
import Quickshell
import qs

// A field that wraps. It grows, then scrolls. The counter shows only with a
// limit, and going over it is said, never blocked.
FocusScope {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property alias label: frame.label
    property alias help: frame.help
    property alias optional: frame.optional
    property alias text: input.text
    property alias rule: check.rule
    property alias problem: check.problem
    property int limit: 0
    property bool loading: false
    property string demo: "" // gallery only

    signal edited

    function verify(): bool {
        return check.run(text);
    }

    implicitWidth: frame.implicitWidth
    implicitHeight: frame.implicitHeight

    Check { id: check }

    FieldFrame {
        id: frame
        anchors.fill: parent
        boxHeight: Math.max(Spec.textareaMin, Math.min(Spec.textareaMax, input.implicitHeight + 2 * Spec.textareaPadding))
        problem: check.problem
        counter: root.limit > 0 ? `${input.length} / ${root.limit}` : ""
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

        ScrollArea {
            id: scroll
            anchors.fill: parent
            anchors.leftMargin: Spec.fieldPadding
            anchors.rightMargin: Spec.fieldPadding
            anchors.topMargin: Spec.textareaPadding
            anchors.bottomMargin: Spec.textareaPadding
            contentHeight: input.implicitHeight
            visible: !root.loading

            TextEdit {
                id: input
                width: scroll.width
                focus: true
                activeFocusOnTab: true
                wrapMode: TextEdit.Wrap
                selectByMouse: true
                color: root.enabled ? root.look.textPrimary : root.look.textDisabled
                font.family: Livery.typeBodyPointer.family
                font.pixelSize: Livery.typeBodyPointer.size * TextSize.of(QsWindow.window)
                selectionColor: root.look.lineDefault
                selectedTextColor: root.look.textPrimary
                cursorDelegate: Caret {}
                Accessible.role: Accessible.EditableText
                Accessible.name: root.label
                Accessible.description: check.problem || root.help
                onCursorRectangleChanged: {
                    const r = cursorRectangle;
                    if (r.y < scroll.contentY)
                        scroll.contentY = r.y;
                    else if (r.y + r.height > scroll.contentY + scroll.height)
                        scroll.contentY = r.y + r.height - scroll.height;
                }
                onTextChanged: if (activeFocus) {
                    check.typed(text);
                    root.edited();
                }
                onActiveFocusChanged: if (!activeFocus) check.left(text)
                Keys.onPressed: event => {
                    Modality.keys = true;
                    // Tab leaves, it never types
                    if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
                        nextItemInFocusChain(event.key === Qt.Key_Tab).forceActiveFocus(Qt.TabFocusReason);
                        event.accepted = true;
                    } else {
                        event.accepted = false;
                    }
                }
            }
        }
        Loading {
            anchors.centerIn: parent
            visible: root.loading
        }
    }
}
