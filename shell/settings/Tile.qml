import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.settings

// One of what this computer has, to use it: a speaker, a microphone.
Control {
    id: root

    property string icon
    property string title
    property bool used: false

    height: Math.max(Spec.tileLeast, 2 * Spec.tilePadding + Spec.tileIcon + Livery.spaceIconLabel + words.height)
    radius: Livery.radiusControlL
    Accessible.role: Accessible.RadioButton
    Accessible.name: title
    Accessible.checked: used

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.used && !root.held ? root.look.bgHover : root.surface(root.look.bgControl)
        border.width: root.used ? Spec.pickLine : 0
        border.color: root.look.signalSelect
    }
    Icon {
        line: Kit.Spec.glyphLineSmall
        x: Spec.tilePadding
        y: Spec.tilePadding
        size: Spec.tileIcon
        name: root.icon
        color: root.used ? root.look.textPrimary : root.look.textSecondary
    }
    Point {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Spec.tilePadding
        implicitWidth: Spec.point
        implicitHeight: Spec.point
        flag: root.look.signalOk
        visible: root.used
    }
    Column {
        id: words
        x: Spec.tilePadding
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Spec.tilePadding
        width: parent.width - 2 * x

        Label {
            width: parent.width
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            font.weight: Livery.typeTitlePointer.weight
            text: root.title
        }
        Label {
            type: Livery.typeCaptionPointer
            color: root.look.textTertiary
            text: root.used ? "In use" : "Use it"
        }
    }
}
