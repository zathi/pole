import QtQuick
import qs
import qs.kit
import qs.center

// A name and what it says: one over the other in a list. On a card both are on one line
// while they fit, and what is longer goes under the name, on two lines at most.
Item {
    id: root

    property string title
    property string text
    property bool alarm: false
    property bool card: false
    readonly property bool inline: card && head.width + Livery.spaceControls + natural.advanceWidth + 1 <= width

    implicitHeight: inline || !body.visible ? head.height : head.height + body.height

    TextMetrics {
        id: natural
        font: body.font
        text: root.text
    }
    Label {
        id: head
        width: Math.min(implicitWidth, root.width)
        leftPadding: root.alarm ? alarm.width + Livery.spaceIconLabel : 0
        elide: Text.ElideRight
        type: Livery.typeTitlePointer
        text: root.title

        Point {
            id: alarm
            anchors.verticalCenter: parent.verticalCenter
            flag: Livery.signalCritical
            visible: root.alarm
        }
    }
    Label {
        id: body
        x: root.inline ? head.width + Livery.spaceControls : 0
        y: root.inline ? (head.height - height) / 2 : head.height
        width: root.width - x
        wrapMode: root.card && !root.inline ? Text.Wrap : Text.NoWrap
        maximumLineCount: root.card && !root.inline ? Spec.cardLines : 1
        elide: Text.ElideRight
        font.pixelSize: (root.card ? Spec.cardText : type.size) * grow
        color: Livery.textSecondary
        text: root.text
        visible: text !== ""
    }
}
