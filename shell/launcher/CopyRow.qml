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
    readonly property bool hidden: Privacy.hides("clipboard")
    readonly property bool picture: copy.kind === "image" && !hidden

    implicitHeight: picture ? Spec.imageRow : Kit.Spec.paletteRow
    focused: false
    Accessible.role: Accessible.ListItem
    Accessible.name: title.plain
    Accessible.selected: selected

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.selected && !root.held ? Livery.bgHover : root.surface("transparent")
    }
    ClippingRectangle {
        id: thumbnail
        x: Kit.Spec.menuItemPadding
        anchors.verticalCenter: parent.verticalCenter
        width: root.picture ? Spec.imageWidth : 0
        height: Spec.imageHeight
        radius: Spec.imageRadius
        color: Livery.bgGroup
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
        anchors.leftMargin: root.picture ? Livery.spaceControls : 0
        anchors.right: tail.left
        anchors.rightMargin: Livery.spaceControls
        anchors.verticalCenter: parent.verticalCenter
        elide: Text.ElideRight
        type: !root.picture && !root.hidden && Copies.isCode(root.copy.text) ? Livery.typeLabelPointer : Livery.typeBodyPointer
        font.pixelSize: (type === Livery.typeLabelPointer ? Kit.Spec.monoField : type.size) * grow
        font.letterSpacing: 0
        color: root.selected || root.hovered ? Livery.textPrimary : Livery.textBody
        plain: root.hidden ? (root.copy.kind === "image" ? "An image" : "Some text") : root.picture ? `Image · ${root.copy.width} × ${root.copy.height}`
            : root.copy.text.trim().replace(/\s+/g, " ").slice(0, Spec.copyLetters)
        query: root.query
    }
    Row {
        id: tail
        anchors.right: parent.right
        anchors.rightMargin: Kit.Spec.menuItemPadding
        anchors.verticalCenter: parent.verticalCenter
        spacing: Livery.spaceControls

        Label {
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeLabelPointer
            font.letterSpacing: 0
            color: Livery.textTertiary
            text: Search.ago(root.copy.at)
        }
        Point {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Kit.Spec.fieldPoint
            implicitHeight: Kit.Spec.fieldPoint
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
