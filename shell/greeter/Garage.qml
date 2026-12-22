import QtQuick
import qs
import qs.kit
import qs.greeter

// The accounts, side by side. The selected one has the purple ring; the arrows move
// it, and so does a click.
Row {
    id: root

    spacing: Livery.spacePanel

    Repeater {
        model: Accounts.names

        Column {
            id: box

            required property string modelData
            required property int index
            readonly property bool selected: index === Accounts.at

            spacing: Livery.spacePanel

            Avatar {
                anchors.horizontalCenter: parent.horizontalCenter
                step: 2
                initials: box.modelData.slice(0, 1)
                hovered: hover.hovered

                FocusRing {
                    on: box.selected
                    around: parent.radius
                }
                HoverHandler { id: hover }
                TapHandler { onTapped: Accounts.at = box.index }
            }
            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                type: Livery.typeTitleTouch
                color: box.selected ? Dark.textPrimary : Dark.textBody
                text: box.modelData
            }
        }
    }
}
