import QtQuick
import qs

// A row you can pick: in a menu, a select, a sidebar, a palette. Selected keeps
// hover's colour and gets the purple point. What you put inside goes on the right.
Control {
    id: root

    property string text
    property string query // typed letters to show in bold
    property string icon
    property string detail // mono, on the right
    property var shortcut: [] // keycaps
    property bool selected: false
    property bool pointFirst: false
    property bool danger: false
    property bool quiet: false // rests in secondary text, as in a sidebar
    property bool onTile: true // what it is on has light: its mark has a line there. False on black
    property bool compact: false // only the icon, named in a tooltip
    default property alias trailing: extra.data

    readonly property bool lit: selected || hovered || held || ringed
    readonly property color ink: !enabled ? root.look.textDisabled
        : danger && !hovered && !selected ? root.look.textDanger
        : lit ? root.look.textPrimary : quiet ? root.look.textSecondary : root.look.textBody

    implicitWidth: compact ? implicitHeight
        : 2 * Spec.menuItemPadding + lead.implicitWidth + (tail.implicitWidth > 0 ? Livery.spacePanel + tail.implicitWidth : 0)
    implicitHeight: Livery.sizeHeightDefault
    radius: Livery.radiusControlS
    Accessible.role: Accessible.ListItem
    Accessible.name: text
    Accessible.selected: selected

    RowMark {
        anchors.fill: parent
        look: root.look
        onTile: root.onTile
        radius: root.radius
        color: root.selected && !root.held ? root.look.bgHover : root.surface("transparent")
    }

    Row {
        id: lead
        x: root.compact ? (root.width - width) / 2 : Spec.menuItemPadding
        anchors.verticalCenter: parent.verticalCenter
        spacing: Spec.fieldGap

        Point {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Spec.fieldPoint
            implicitHeight: Spec.fieldPoint
            flag: root.look.signalSelect
            visible: root.selected && root.pointFirst
        }
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            color: !root.enabled ? root.look.textDisabled : root.quiet && root.lit ? root.look.textPrimary : root.look.textSecondary
            visible: name !== ""
        }
        Match {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Math.max(0, root.width - 2 * Spec.menuItemPadding - x
                - (tail.implicitWidth > 0 ? Spec.fieldGap + tail.implicitWidth : 0)))
            elide: Text.ElideRight
            color: root.ink
            plain: root.text
            query: root.query
            visible: !root.compact
        }
    }

    Row {
        id: tail
        anchors.right: parent.right
        anchors.rightMargin: Spec.menuItemPadding
        anchors.verticalCenter: parent.verticalCenter
        spacing: Livery.spaceIconLabel
        visible: !root.compact

        Row {
            id: extra
            anchors.verticalCenter: parent.verticalCenter
            visible: children.length > 0
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeLabelPointer
            font.pixelSize: Spec.monoField * grow
            font.letterSpacing: 0
            color: root.look.textTertiary
            text: root.detail
            visible: text !== ""
        }
        Loading {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.loading
        }
        Point {
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: Spec.fieldPoint
            implicitHeight: Spec.fieldPoint
            flag: root.error ? root.look.signalCaution : root.look.signalSelect
            visible: root.error || (root.selected && !root.pointFirst)
        }
        Repeater {
            model: root.shortcut

            Keycap {
                required property string modelData
                enabled: root.enabled
                text: modelData
            }
        }
    }

    Tooltip {
        text: root.compact ? root.text : ""
        wanted: root.hovered || root.ringed
    }
}
