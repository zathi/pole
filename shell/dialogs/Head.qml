import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.dialogs

// Who asks, and what for.
Item {
    id: root

    property string icon
    property string picture // the app's own icon, in place of ours
    property string title
    property string text

    implicitHeight: Math.max(tile.height, words.implicitHeight)

    Rectangle {
        id: tile
        width: Spec.tile
        height: Spec.tile
        radius: Spec.tileRadius
        color: Livery.bgControl

        Icon {
            anchors.centerIn: parent
            name: root.icon
            size: Spec.tileIcon
            visible: image.status !== Image.Ready
        }
        Image {
            id: image
            anchors.centerIn: parent
            width: Spec.tileIcon
            height: Spec.tileIcon
            sourceSize: Qt.size(2 * width, 2 * height)
            source: root.picture === "" ? "" : Quickshell.iconPath(root.picture, true)
        }
    }
    Column {
        id: words
        anchors.left: tile.right
        anchors.right: parent.right
        anchors.leftMargin: Spec.tileGap
        spacing: Spec.titleGap

        Label {
            width: parent.width
            font.pixelSize: Spec.title
            font.weight: Kit.Spec.partWeight
            wrapMode: Text.Wrap
            text: root.title
        }
        Label {
            width: parent.width
            color: Livery.textSecondary
            wrapMode: Text.Wrap
            text: root.text
            visible: text !== ""
        }
    }
}
