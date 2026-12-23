import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.panels

// One quick setting. Lit is chalk. The arrow at its side opens its page. While
// the tiles are edited it shows a grip, its width and a way out instead.
Control {
    id: root

    property string name
    property string text
    property bool lit: false
    property bool ok: false // a green point: it is connected, with nothing to switch
    property bool opens: false
    property bool editing: false
    property bool wide: false
    property bool lifted: false // being dragged

    readonly property color ink: !enabled ? root.look.textDisabled : lit ? root.look.textInverse : root.look.textPrimary
    readonly property color faint: !enabled ? root.look.textDisabled : lit ? root.look.textInverse : root.look.textTertiary

    signal opened
    signal widened
    signal removed
    signal grabbed(point at) // where, in the scene: the tile itself moves
    signal carried(point at)
    signal dropped

    implicitHeight: Spec.tile
    radius: Livery.radiusControlL
    Accessible.role: editing ? Accessible.ListItem : Accessible.CheckBox
    Accessible.name: name
    Accessible.description: text
    Accessible.checked: lit

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: !root.enabled ? root.look.bgGroup
            : root.lit ? (root.hovered || root.held ? root.look.textBody : root.look.bgInverse)
            : root.interactive ? root.surface(root.look.bgControl) : root.look.bgControl
    }
    Column {
        x: Spec.tilePadding
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - x - (root.editing ? 2 * Spec.editButton + Livery.spaceChip + Spec.editInset
            : root.opens ? Spec.tileSide + Spec.editInset : Spec.tilePadding)
        spacing: Spec.tileTextGap

        Row {
            spacing: Livery.spaceIconLabel

            Point {
                anchors.verticalCenter: parent.verticalCenter
                flag: root.look.signalOk
                visible: root.ok
            }
            Label {
                font.weight: Kit.Spec.partWeight
                color: root.ink
                text: root.name
            }
        }
        Label {
            width: parent.width
            elide: Text.ElideRight
            type: Livery.typeCaptionPointer
            color: root.faint
            text: root.text
        }
    }

    Side {
        anchors.right: parent.right
        anchors.rightMargin: Spec.editInset
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: Spec.tileSide
        implicitHeight: Spec.tileSide
        icon: "next"
        tip: root.name
        visible: root.opens && !root.editing
        onClicked: root.opened()
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Spec.editInset
        spacing: Livery.spaceChip
        visible: root.editing

        Side {
            icon: root.wide ? "previous" : "next"
            tip: root.wide ? "One column" : "Two columns"
            onClicked: root.widened()
        }
        Side {
            icon: "close"
            tip: "Remove"
            onClicked: root.removed()
        }
    }
    Item {
        anchors.right: parent.right
        width: Spec.gripReach + Spec.editInset
        height: Spec.gripReach + Spec.editInset
        visible: root.editing

        Grid {
            anchors.centerIn: parent
            columns: 2
            spacing: Spec.gripGap

            Repeater {
                model: 6

                Rectangle {
                    width: Spec.grip
                    height: Spec.grip
                    radius: height / 2
                    color: root.faint
                }
            }
        }
        HoverHandler { cursorShape: root.lifted ? Qt.ClosedHandCursor : Qt.OpenHandCursor }
        DragHandler {
            target: null
            dragThreshold: 0
            onActiveChanged: active ? root.grabbed(centroid.scenePressPosition) : root.dropped()
            onCentroidChanged: if (active) root.carried(centroid.scenePosition)
        }
    }

    component Side: Control {
        id: side

        property string icon
        property string tip

        implicitWidth: Spec.editButton
        implicitHeight: Spec.editButton
        radius: Livery.radiusKey
        focusItem: root.focusItem // the tile's own keys do the same
        focused: false
        Accessible.role: Accessible.Button
        Accessible.name: tip

        Rectangle {
            anchors.fill: parent
            radius: side.radius
            color: side.hovered ? (root.lit ? root.look.textSecondary : root.look.lineDefault) : "transparent"
        }
        Icon {
            anchors.centerIn: parent
            size: Kit.Spec.iconSmall
            name: side.icon
            color: root.ink
        }
        Tooltip {
            text: side.tip
            wanted: side.hovered && root.editing
        }
    }
}
