import QtQuick
import qs
import qs.kit
import qs.center

// What Pole itself says, on a card: a name and a sentence, both on one line while they
// fit. What is longer goes under the name, on two lines at most.
Item {
    id: root

    property string title
    property string text
    readonly property bool inline: head.width + Livery.spaceControls + natural.advanceWidth + 1 <= width

    implicitHeight: inline || !body.visible ? head.height : head.height + body.height

    TextMetrics {
        id: natural
        font: body.font
        text: root.text
    }
    Label {
        id: head
        width: Math.min(implicitWidth, root.width)
        elide: Text.ElideRight
        type: Livery.typeTitlePointer
        text: root.title
    }
    Label {
        id: body
        x: root.inline ? head.width + Livery.spaceControls : 0
        y: root.inline ? (head.height - height) / 2 : head.height
        width: root.width - x
        wrapMode: root.inline ? Text.NoWrap : Text.Wrap
        maximumLineCount: root.inline ? 1 : Spec.cardLines
        elide: Text.ElideRight
        color: Livery.textSecondary
        text: root.text
        visible: text !== ""
    }
}
