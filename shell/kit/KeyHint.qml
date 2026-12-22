import QtQuick
import Quickshell
import qs

// Keys and what they do: KeyHint { keys: ["↑", "↓"]; text: "move" }
Row {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property var keys: []
    property string text

    spacing: Spec.keyLabelGap

    Repeater {
        model: root.keys

        Keycap {
            required property string modelData
            text: modelData
        }
    }
    Label {
        anchors.verticalCenter: parent.verticalCenter
        type: Livery.typeCaptionPointer
        color: root.look.textTertiary
        text: root.text
        visible: text !== ""
    }
}
