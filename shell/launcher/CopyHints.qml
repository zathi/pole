import QtQuick
import qs.kit
import qs.kit as Kit
import qs.launcher

// The clipboard's keys that work right now.
Row {
    id: root

    property var copy // the selected one, or null

    spacing: Kit.Spec.paletteFooterGap

    KeyHint { keys: ["↵"]; text: Options.pastes ? "Paste" : "Copy"; visible: root.copy !== null }
    KeyHint { keys: ["Del"]; text: "Remove"; visible: root.copy !== null }
    KeyHint { keys: ["Ctrl", "P"]; text: root.copy?.pinned ? "Unpin" : "Pin"; visible: root.copy !== null }
    KeyHint { keys: ["Esc"]; text: "Close" }
}
