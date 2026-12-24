import QtQuick
import Quickshell
import qs
import qs.kit
import qs.dialogs

// Who asks, and what for.
Item {
    id: root

    property string icon
    property string picture // the app's own icon, in place of ours
    property string title
    property string text
    readonly property alias lines: words.lineCount // of the text

    implicitHeight: Math.max(well.height, column.implicitHeight)

    IconWell {
        id: well
        anchors.verticalCenter: parent.verticalCenter
        size: Spec.well
        iconSize: Spec.wellIcon
        icon: image.status === Image.Ready ? "" : root.icon

        Image {
            id: image
            anchors.centerIn: parent
            width: Spec.wellIcon
            height: Spec.wellIcon
            sourceSize: Qt.size(2 * width, 2 * height)
            source: root.picture === "" ? "" : Quickshell.iconPath(root.picture, true)
        }
    }
    Column {
        id: column
        anchors.left: well.right
        anchors.right: parent.right
        anchors.leftMargin: Spec.wellGap
        anchors.verticalCenter: parent.verticalCenter
        spacing: Spec.titleGap

        Label {
            width: parent.width
            type: Livery.typeSectionPointer
            wrapMode: Text.Wrap
            text: root.title
        }
        Label {
            id: words
            width: parent.width
            color: Livery.textSecondary
            wrapMode: Text.Wrap
            text: root.text
            visible: text !== ""
        }
    }
}
