import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// A pinned app, a tile of its own, with the number that opens it with ctrl.
Control {
    id: root

    required property var app
    required property int number
    property bool selected: false
    property bool bare: false // its ground is drawn elsewhere

    implicitHeight: Spec.tilePin
    radius: Livery.radiusCard
    focused: false
    Accessible.role: Accessible.Button
    Accessible.name: app.name
    Accessible.selected: selected

    Tile {
        anchors.fill: parent
        bare: root.bare
        color: root.held ? Livery.bgControl : root.selected || root.hovered ? Livery.bgHover : Livery.bgGroup
    }
    Column {
        anchors.centerIn: parent
        spacing: Spec.tilePinGap

        AppIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Spec.tilePinIcon
            height: Spec.tilePinIcon
            name: root.app.icon || "?"
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(implicitWidth, root.width - 2 * Livery.spaceControls)
            elide: Text.ElideRight
            type: Livery.typeTitlePointer
            text: root.app.name
        }
    }
    Label {
        anchors.right: parent.right
        anchors.rightMargin: Livery.spaceControls
        y: Spec.tilePinNumber
        type: Livery.typeLabelPointer
        font.pixelSize: Kit.Spec.monoField * grow
        font.letterSpacing: 0
        color: Livery.textSecondary
        text: String(root.number)
    }
}
