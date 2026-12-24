import QtQuick
import qs.kit
import qs.kit as Kit
import qs.launcher

// The clipboard's keys that work right now.
Row {
    id: root

    property var copy // the selected one, or null
    property real room: Infinity // with larger text, the key everyone knows is left out first

    spacing: Kit.Spec.paletteFooterGap

    KeyHint { id: paste; keys: ["↵"]; text: Options.pastes ? "Paste" : "Copy"; visible: root.copy !== null }
    KeyHint { id: remove; keys: ["Del"]; text: "Remove"; visible: root.copy !== null }
    KeyHint { id: pin; keys: ["Ctrl", "P"]; text: root.copy?.pinned ? "Unpin" : "Pin"; visible: root.copy !== null }
    KeyHint {
        id: leave
        keys: ["Esc"]
        text: "Close"
        visible: root.copy === null
            || paste.implicitWidth + remove.implicitWidth + pin.implicitWidth + leave.implicitWidth + 3 * root.spacing <= root.room
    }
}
