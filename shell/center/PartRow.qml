import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.center

// One thing to choose in an open list: its name, a line about it, and what a click does.
Item {
    id: root

    property string name
    property string text
    property string say
    property bool chosen: false
    property bool busy: false
    property bool still: false // a click does nothing
    property bool open: false // there is more under it
    default property alias more: under.data

    signal clicked

    width: parent?.width ?? 0
    implicitHeight: row.height + (open ? under.childrenRect.height + Livery.spaceControls : 0)

    Rectangle {
        anchors.fill: parent
        radius: row.radius
        color: root.chosen || root.open ? Livery.bgHover : row.surface("transparent")
    }
    Control {
        id: row
        width: parent.width
        height: Spec.partRow
        radius: Livery.radiusControlL
        loading: root.busy
        interactive: !root.still
        activeFocusOnTab: true
        focused: false // its ring sits outside, where the list would cut it: the one below stands in
        Accessible.role: Accessible.Button
        Accessible.name: root.name
        Accessible.description: `${root.text}, ${root.say}`
        onClicked: if (!root.still) root.clicked()
        onActiveFocusChanged: if (activeFocus) root.parent?.reached?.(root)

        Rectangle {
            anchors.fill: parent
            radius: row.radius
            color: "transparent"
            border.width: Kit.Spec.focusLine
            border.color: Livery.focusRing
            visible: row.activeFocus && Modality.keys
        }
        Column {
            x: Livery.spacePanel
            width: side.x - x - Livery.spaceControls
            anchors.verticalCenter: parent.verticalCenter

            Label {
                width: parent.width
                elide: Text.ElideRight
                type: Livery.typeBodyTouch
                font.weight: Spec.partWeight
                lineHeight: Math.round(Livery.typeTitlePointer.lineHeight * type.size)
                text: root.name
            }
            Label {
                width: parent.width
                elide: Text.ElideRight
                color: Livery.textSecondary
                text: root.text
                visible: text !== ""
            }
        }
        Item {
            id: side
            anchors.right: parent.right
            anchors.rightMargin: Livery.spacePanel
            width: root.busy ? wait.width : says.width
            height: parent.height

            Label {
                id: says
                anchors.verticalCenter: parent.verticalCenter
                font.weight: Spec.partWeight
                color: root.chosen ? Livery.textPrimary : Livery.textSecondary
                text: root.say
                visible: !root.busy
            }
            Loading {
                id: wait
                anchors.verticalCenter: parent.verticalCenter
                visible: root.busy
            }
        }
    }
    Item {
        id: under
        x: Livery.spacePanel
        y: row.height
        width: parent.width - 2 * x
        height: childrenRect.height
        visible: root.open
    }
}
