import QtQuick
import QtQuick.Templates as T
import qs

// Details you glance at without leaving the page. Slides in from the right and
// leaves the way it came; Esc or a click on the scrim closes it.
Modal {
    id: root

    property string title
    default property alias details: body.data

    x: parent.width - width
    width: Spec.drawerWidth
    height: parent.height
    padding: Spec.drawerPadding
    // on the release, as Popover
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnReleaseOutside

    enter: Transition { Morph { property: "x"; from: root.parent.width; to: root.parent.width - root.width } }
    exit: Transition { Morph { property: "x"; from: root.parent.width - root.width; to: root.parent.width } }

    background: Item {
        Elevation {
            anchors.fill: parent
            radius: Livery.radiusCard
        }
        Rectangle {
            anchors.fill: parent
            topLeftRadius: Livery.radiusCard
            bottomLeftRadius: Livery.radiusCard
            color: root.look.bgPanel
        }
    }

    contentItem: Item {
        Label {
            anchors.left: parent.left
            anchors.right: close.left
            anchors.rightMargin: Livery.spaceControls
            anchors.verticalCenter: close.verticalCenter
            type: Livery.typeTitlePointer
            font.pixelSize: Spec.drawerTitle * grow
            elide: Text.ElideRight
            text: root.title
        }
        KeyButton {
            id: close
            anchors.right: parent.right
            focus: true
            text: "Esc"
            Accessible.name: "Close"
            onClicked: root.close()
        }
        Column {
            id: body
            anchors.top: close.bottom
            anchors.topMargin: Livery.spaceControls
            width: parent.width
            spacing: Livery.spaceIconLabel
        }
    }
}
