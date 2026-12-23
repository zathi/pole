import QtQuick
import Quickshell.Widgets
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// A wallpaper among the others: the picture, and its name under it.
Control {
    id: root

    property var result
    property string query
    property bool selected: false
    property string number // its key while ctrl is down, or ""

    // it has nothing to hold or to turn
    function turn(up: bool, small: bool): bool { return false; }
    function letGo(): void {}

    focused: false
    Accessible.role: Accessible.ListItem
    Accessible.name: result.text
    Accessible.selected: selected

    ClippingRectangle {
        width: parent.width
        height: Spec.tilePicture
        radius: Livery.radiusControlL
        color: Livery.bgControl

        Image {
            anchors.fill: parent
            asynchronous: true
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: 2 * Spec.tilePictureWidth
            source: Thumbs.of(root.result.picture)
        }
        Ring {
            radius: Livery.radiusControlL
            visible: root.selected
        }
        Keycap {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Livery.spaceIconLabel
            text: root.number
            visible: root.number !== ""
        }
    }
    Match {
        id: title
        x: Livery.spaceChip
        y: Spec.tilePicture + Spec.tileName
        width: state.x - x - Livery.spaceIconLabel
        elide: Text.ElideRight
        type: Livery.typeTitlePointer
        font.weight: Livery.typeBodyPointer.weight
        color: root.selected || root.hovered ? Livery.textPrimary : Livery.textBody
        plain: root.result.text
        query: root.query
    }
    Label {
        id: state
        anchors.right: parent.right
        anchors.rightMargin: Livery.spaceChip
        anchors.verticalCenter: title.verticalCenter
        type: Livery.typeLabelPointer
        font.pixelSize: Kit.Spec.monoField * grow
        font.letterSpacing: 0
        color: Livery.textSecondary
        text: root.result.state ?? ""
    }
}
