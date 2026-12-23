import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.panels

// Over the notifications of an app that is unfolded: a click folds them again, and
// none is dismissed.
Control {
    id: root

    property string name
    property int count

    width: parent?.width ?? 0
    implicitHeight: Spec.groupHead
    radius: Livery.radiusKey
    Accessible.role: Accessible.Button
    Accessible.name: `Show less of ${name}`

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.surface("transparent")
    }
    Label {
        x: Spec.tilePadding
        anchors.verticalCenter: parent.verticalCenter
        width: less.x - x - Livery.spaceControls
        elide: Text.ElideRight
        type: Livery.typeLabelPointer
        font.letterSpacing: 0
        color: root.look.textTertiary
        text: [root.name, root.count].filter(t => t).join(" · ")
    }
    Label {
        id: less
        anchors.right: arrow.left
        anchors.rightMargin: Livery.spaceIconLabel
        anchors.verticalCenter: parent.verticalCenter
        type: Livery.typeCaptionPointer
        color: root.hovered ? root.look.textPrimary : root.look.textSecondary
        text: "Show less"
    }
    Icon {
        id: arrow
        anchors.right: parent.right
        anchors.rightMargin: Spec.tilePadding
        anchors.verticalCenter: parent.verticalCenter
        size: Kit.Spec.iconSmall
        name: "down"
        rotation: 180
        color: less.color
    }
}
