import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.settings

// Press the new key for one of Pole's actions. While it listens, niri leaves its
// own keys alone.
Modal {
    id: root

    property var action: null
    property string bind // what was pressed
    property string holding // the modifiers held so far
    readonly property bool listening: opened && bind === ""
    readonly property string taken: bind !== "" && action ? Binds.taken(bind, action.id) : ""

    function record(what: var): void {
        action = what;
        again();
        open();
    }
    function again(): void {
        bind = "";
        holding = "";
        keys.forceActiveFocus(Qt.PopupFocusReason);
    }

    x: Math.round((parent.width - width) / 2)
    y: Math.round((parent.height - height) / 2)
    width: Spec.recorder
    padding: Spec.gap
    onOpened: keys.forceActiveFocus(Qt.PopupFocusReason)

    enter: Transition { Morph { property: "opacity"; from: 0; to: 1 } }
    exit: Transition { Morph { property: "opacity"; from: 1; to: 0 } }
    background: Surface { elevation: Livery.elevationOverlay }

    contentItem: Column {
        spacing: Spec.gap

        ShortcutInhibitor {
            window: root.contentItem.QsWindow.window
            enabled: root.listening
        }

        Label {
            width: parent.width
            type: Livery.typeSectionPointer
            text: `a key for ${root.action?.title ?? ""}`
        }
        Item {
            id: keys
            width: parent.width
            height: Spec.recorderKeys
            Accessible.role: Accessible.StaticText
            Accessible.name: hint.text

            // before a shortcut of this window takes it
            Keys.onShortcutOverride: event => event.accepted = root.listening && event.key !== Qt.Key_Escape
            Keys.onPressed: event => {
                if (!root.listening || event.key === Qt.Key_Escape && event.modifiers === Qt.NoModifier)
                    return;
                event.accepted = true;
                const key = Binds.written(event);
                if (key !== "" && Binds.usable(key)) {
                    root.bind = key;
                    use.forceActiveFocus(Qt.PopupFocusReason);
                } else
                    root.holding = Binds.held(event.modifiers).join("+");
            }
            Keys.onReleased: event => root.holding = Binds.held(event.modifiers).join("+")

            BigKeys {
                anchors.centerIn: parent
                bind: root.bind || root.holding
                // long names still fit
                scale: Math.min(1, parent.width / Math.max(1, implicitWidth))
            }
            Label {
                anchors.centerIn: parent
                color: look.textTertiary
                text: "press the keys"
                visible: root.bind === "" && root.holding === ""
            }
        }
        Label {
            id: hint
            width: parent.width
            type: Livery.typeCaptionPointer
            color: look.textSecondary
            wrapMode: Text.WordWrap
            text: root.bind === "" ? "with mod, ctrl or alt, or a key such as f5 or print"
                : root.taken !== "" ? `used by ${root.taken} now; take that one out of niri's config` : "nothing else uses it"
        }
        Row {
            anchors.right: parent.right
            spacing: Livery.spaceControls

            Keycap {
                anchors.verticalCenter: parent.verticalCenter
                text: "esc"
            }
            Button {
                text: "cancel"
                onClicked: root.close()
            }
            Button {
                text: "again"
                visible: root.bind !== ""
                onClicked: root.again()
            }
            Button {
                id: use
                kind: "primary"
                text: "use it"
                key: activeFocus ? "↵" : ""
                visible: root.bind !== ""
                onClicked: {
                    NiriFile.setBind(root.action.id, root.bind);
                    root.close();
                }
            }
        }
    }
}
