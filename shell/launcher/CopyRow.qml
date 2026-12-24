import QtQuick
import Quickshell.Widgets
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.launcher

// Something that was copied: a line of text, or a picture.
Control {
    id: root

    property var copy
    property string query
    property bool selected: false
    property bool large: false // a row of a tile
    property bool onTile: large // what it is on has light
    readonly property bool hidden: Privacy.hides("clipboard")
    readonly property bool picture: copy.kind === "image" && !hidden

    radius: large ? Livery.radiusControlL : Livery.radiusControl
    implicitHeight: large ? (picture ? Spec.tileImageRow : Spec.tileRow) : picture ? Spec.imageRow : Kit.Spec.paletteRow
    focused: false
    Accessible.role: Accessible.ListItem
    Accessible.name: title.plain
    Accessible.selected: selected

    RowMark {
        onTile: root.onTile
        anchors.fill: parent
        radius: root.radius
        color: root.selected && !root.held ? Livery.bgHover
            : root.onTile && root.held ? Livery.bgControl : root.surface("transparent")
    }
    ClippingRectangle {
        id: thumbnail
        x: root.large ? Livery.spacePanel : Kit.Spec.menuItemPadding
        anchors.verticalCenter: parent.verticalCenter
        width: !root.picture ? 0 : root.large ? Spec.tileImageWidth : Spec.imageWidth
        height: root.large ? Spec.tileImageHeight : Spec.imageHeight
        radius: root.large ? Livery.radiusControlS : Spec.imageRadius
        color: root.onTile ? Livery.bgControl : Livery.bgGroup
        visible: root.picture

        Image {
            anchors.fill: parent
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: 2 * width
            source: root.picture ? "file://" + Copies.pathOf(root.copy) : ""
        }
    }
    Match {
        id: title
        anchors.left: thumbnail.right
        anchors.leftMargin: !root.picture ? 0 : root.large ? Spec.tileRowGap : Livery.spaceControls
        anchors.right: tail.left
        anchors.rightMargin: Livery.spaceControls
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        type: !root.picture && !root.hidden && Copies.isCode(root.copy.text) ? Livery.typeLabelPointer
            : root.large ? Livery.typeBodyTouch : Livery.typeBodyPointer
        font.pixelSize: (type !== Livery.typeLabelPointer ? type.size : root.large ? Spec.tileCode : Kit.Spec.monoField) * grow
        font.letterSpacing: 0
        color: root.selected || root.hovered ? Livery.textPrimary : Livery.textBody
        plain: root.hidden ? (root.copy.kind === "image" ? "An image" : "Some text") : root.picture ? `Image · ${root.copy.width} × ${root.copy.height}`
            : root.copy.text.trim().replace(/\s+/g, " ").slice(0, Spec.copyLetters)
        query: root.query
    }
    Row {
        id: tail
        anchors.right: parent.right
        anchors.rightMargin: root.large ? Livery.spaceControls : Kit.Spec.menuItemPadding
        anchors.verticalCenter: parent.verticalCenter
        spacing: Livery.spaceControls

        Label {
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeLabelPointer
            font.pixelSize: Kit.Spec.monoField * grow
            font.letterSpacing: 0
            color: root.large ? Livery.textSecondary : Livery.textTertiary
            text: Search.ago(root.copy.at)
        }
        Point {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: root.large ? Kit.Spec.point : Kit.Spec.fieldPoint
            implicitHeight: implicitWidth
            flag: Livery.signalSelect
            visible: root.selected
        }
        Keycap {
            anchors.verticalCenter: parent.verticalCenter
            text: "↵"
            visible: root.selected
        }
    }
}
