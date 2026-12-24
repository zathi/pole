import QtQuick
import qs
import qs.kit
import qs.panels

// What a tile of the power menu looks like: its glyph and its name. One that cannot be
// undone has them in red, says that it is held, and fills as it is.
Item {
    id: root

    required property Control on // what is pressed: its state shows here
    property string icon
    property string name
    property bool danger: false
    property bool armed: false
    property real progress: 0

    anchors.fill: parent

    TileSurface {
        anchors.fill: parent
        color: root.on.surface("transparent")
    }
    HoldFill {
        anchors.fill: parent
        radius: Livery.radiusCard
        progress: root.progress
    }
    IconWell {
        id: well
        x: Spec.powerPadding
        anchors.verticalCenter: parent.verticalCenter
        icon: root.icon
        ink: root.danger ? Livery.textDanger : Livery.textPrimary

        Binding on color {
            value: Livery.bgDanger
            when: root.danger
        }
    }
    Column {
        x: well.x + well.width + Spec.gap
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - x - Spec.powerPadding

        Label { // armed, it says more: on two lines
            width: parent.width
            wrapMode: Text.Wrap
            type: Livery.typeTitlePointer
            text: root.name
        }
        Label {
            width: parent.width
            elide: Text.ElideRight
            color: Livery.textSecondary
            text: "Hold"
            visible: root.danger && !root.armed
        }
    }
}
