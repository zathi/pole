import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// How many there are, or the prefixes, and the keys that work right now.
Item {
    id: root

    required property var view // View.qml
    property bool large: false // a tile of its own
    property color faint: large ? Livery.textSecondary : Livery.textTertiary

    // the way to a window needs the room of what the prefixes are for
    readonly property bool brief: (root.view.result?.live ?? false) && (!large || Kit.TextSize.of(QsWindow.window) > 1)

    Label {
        x: Livery.spacePanel
        anchors.verticalCenter: parent.verticalCenter
        type: Livery.typeLabelPointer
        font.pixelSize: Kit.Spec.monoField * grow
        font.letterSpacing: 0
        color: root.faint
        text: root.view.nothing ? "No results" : root.view.results.length === 1 ? "1 result" : `${root.view.results.length} results`
        visible: root.view.query.trim() !== "" && !root.view.summing
    }
    // the prefixes; only their keys when the way to a window needs the room
    Row {
        id: prefixes
        x: Livery.spacePanel
        anchors.verticalCenter: parent.verticalCenter
        spacing: Kit.Spec.paletteFooterGap
        visible: root.view.query.trim() === ""

        Repeater {
            model: [{ key: "=", text: "Calculate" }, { key: ">", text: "Actions" }, { key: "/", text: "Files" }, { key: "@", text: "Windows" }].filter(p => Search.prefixes.includes(p.key))

            KeyHint {
                required property var modelData
                keys: [modelData.key]
                text: root.brief ? "" : modelData.text
            }
        }
        KeyHint {
            keys: [Apps.pinned.length > 1 ? `Ctrl 1–${Apps.pinned.length}` : "Ctrl 1"]
            text: root.brief ? "" : "Pinned"
            visible: root.large && root.view.pinning
        }
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: Livery.spacePanel
        anchors.verticalCenter: parent.verticalCenter
        spacing: Kit.Spec.paletteFooterGap

        KeyHint { keys: ["↑", "↓"]; text: "Move"; visible: root.view.results.length > 1 && !prefixes.visible }
        KeyHint { keys: ["Tab"]; text: "Group"; visible: root.view.grouped }
        KeyHint { keys: ["←", "→"]; text: "Adjust"; visible: (root.view.result?.dial ?? null) !== null }
        KeyHint { keys: ["Ctrl", "↵"]; text: "Go to its window"; visible: root.view.result?.live ?? false }
        KeyHint { keys: ["↵"]; text: root.view.result?.hold ? "Hold" : "Open"; visible: (root.view.result?.run ?? null) !== null }
        KeyHint { keys: ["↑"]; text: "Earlier"; visible: root.view.summing && Sums.past.length > 0 }
        KeyHint { keys: ["↵"]; text: "Copy"; visible: root.view.summing && root.view.sum.ready }
        KeyHint { keys: ["Shift", "↵"]; text: "Paste"; visible: root.view.summing && root.view.sum.ready }
        KeyHint { keys: ["Esc"]; text: "Close" }
    }
}
