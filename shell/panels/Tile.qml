import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.panels

// One quick setting. Only its circle switches, and only the circle turns chalk. The arrow
// opens its page. While the tiles are edited it shows a grip, its width and a way out instead.
Control {
    id: root

    property string icon
    property string name
    property string text
    property bool lit: false
    property bool acts: true // there is something to switch
    property bool opens: false
    property bool editing: false
    property bool wide: false
    property bool lifted: false // being dragged
    readonly property alias well: circle

    signal used
    signal opened
    signal widened
    signal removed
    signal grabbed(point at) // where, in the scene: the tile itself moves
    signal carried(point at)
    signal dropped

    implicitHeight: Spec.tile
    radius: Livery.radiusCard
    interactive: false
    Accessible.role: editing ? Accessible.ListItem : Accessible.CheckBox
    Accessible.name: name
    Accessible.description: text
    Accessible.checked: lit
    Accessible.onPressAction: if (enabled && acts && !editing) used()

    TileSurface { anchors.fill: parent }

    Control {
        id: circle
        x: Spec.tilePadding
        y: Spec.tilePadding
        implicitWidth: well.size
        implicitHeight: well.size
        radius: height / 2
        interactive: root.acts && !root.editing
        focusItem: root.focusItem // the tile has the ring
        focused: false
        Accessible.ignored: true
        onClicked: root.used()

        IconWell {
            id: well
            readonly property color rest: Livery.theme === "light" || Livery.theme === "high-contrast" ? Livery.lineDefault : Livery.bgHover
            icon: root.icon
            on: root.lit && root.enabled

            Binding on color {
                value: well.on ? Livery.textBody : well.rest
                when: circle.hovered && circle.interactive
            }
        }
    }
    Column {
        x: Spec.tilePadding
        y: circle.y + circle.height + Spec.tileTextTop
        width: parent.width - 2 * x

        Label {
            width: parent.width
            elide: Text.ElideRight
            type: Livery.typeTitlePointer
            color: root.enabled ? Livery.textPrimary : Livery.textDisabled
            text: root.name
        }
        Label {
            width: parent.width
            elide: Text.ElideRight
            color: root.enabled ? Livery.textSecondary : Livery.textDisabled
            text: root.text
        }
    }

    Side {
        anchors.right: parent.right
        anchors.rightMargin: Spec.sideInset
        y: circle.y + (circle.height - height) / 2
        implicitWidth: Spec.tileSide
        implicitHeight: Spec.tileSide
        icon: "next"
        tip: root.name
        visible: root.opens && !root.editing
        onClicked: root.opened()
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Spec.editInset
        y: circle.y + circle.height - height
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
                    color: Livery.textTertiary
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
            color: side.hovered ? Livery.lineDefault : "transparent"
        }
        Icon {
            anchors.centerIn: parent
            size: Kit.Spec.iconSmall
            name: side.icon
            color: root.enabled ? Livery.textSecondary : Livery.textDisabled
        }
        Tooltip {
            text: side.tip
            wanted: side.hovered && root.editing
        }
    }
}
