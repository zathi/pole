import QtQuick
import qs
import qs.kit
import qs.island

// One thing to do from the island: its glyph, its key and its name.
Control {
    id: root

    property string opens // what it opens, by the name in Actions
    property string glyph
    property string name
    property string key

    enabled: Actions.offers(opens)
    implicitHeight: Spec.action
    radius: Livery.radiusControlL
    Accessible.role: Accessible.Button
    Accessible.name: name
    onClicked: Actions.go(opens)

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.surface(Livery.bgControl)
    }
    Icon {
        x: Spec.actionPadding
        y: Spec.actionPadding
        name: root.glyph
        size: Spec.actionIcon
        color: label.color
    }
    Keycap {
        anchors.right: parent.right
        anchors.rightMargin: Spec.actionPadding
        y: Spec.actionPadding
        text: root.key
    }
    Words {
        id: label
        x: Spec.actionPadding
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Spec.actionPadding
        width: parent.width - 2 * x
        elide: Text.ElideRight
        color: root.enabled ? Livery.textPrimary : Livery.textDisabled
        text: root.name
    }
}
