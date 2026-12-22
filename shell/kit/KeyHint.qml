import QtQuick
import qs

// Keys and what they do: KeyHint { keys: ["↑", "↓"]; text: "move" }
Row {
    id: root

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
        color: Livery.textTertiary
        text: root.text
        visible: text !== ""
    }
}
