import QtQuick
import qs
import qs.kit
import qs.kit as Kit

// A network or a device in a list: a green point when it is connected, how strong
// or how full it is in three sectors, and more under it when it is opened.
Item {
    id: root

    property string name
    property string text // how it is doing, when that needs words
    property bool connected: false
    property bool busy: false
    property bool locked: false
    property real level: -1 // 0 to 1, or -1 for none
    property bool numbered: false // the level is also written
    property bool open: false
    default property alias more: under.data

    signal clicked

    width: parent?.width ?? 0
    implicitHeight: row.height + (open ? under.implicitHeight + Livery.spaceControls : 0)
    clip: true

    Behavior on implicitHeight { Morph {} }

    Control {
        id: row
        width: parent.width
        height: Livery.sizeHeightTouch
        radius: Livery.radiusControlL
        focused: false // its ring sits outside, where a list would cut it: the one below stands in
        loading: root.busy
        Accessible.role: Accessible.Button
        Accessible.name: root.name
        Accessible.description: root.connected ? "Connected" : root.text
        onClicked: root.clicked()

        RowMark {
            anchors.fill: parent
            anchors.margins: Kit.Spec.rowInset
            radius: Livery.radiusControlS
            color: row.surface("transparent")
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: Kit.Spec.rowInset
            radius: Livery.radiusControlS
            color: "transparent"
            border.width: Kit.Spec.focusLine
            border.color: row.look.focusRing
            visible: row.activeFocus && Modality.keys
        }
        Row {
            x: Livery.spaceControls
            anchors.verticalCenter: parent.verticalCenter
            spacing: Livery.spaceIconLabel

            Point {
                anchors.verticalCenter: parent.verticalCenter
                on: root.connected
                flag: row.look.signalOk
            }
            Label {
                width: Math.min(implicitWidth, row.width - side.width - 3 * Livery.spaceControls - Livery.spaceIconLabel
                    - (state_.visible ? state_.implicitWidth + Livery.spaceIconLabel : 0))
                elide: Text.ElideRight
                text: root.name
            }
            Label {
                id: state_
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeBodyPointer
                color: row.look.textTertiary
                text: root.text
                visible: text !== ""
            }
        }
        Row {
            id: side
            anchors.right: parent.right
            anchors.rightMargin: Livery.spaceControls
            anchors.verticalCenter: parent.verticalCenter
            spacing: Livery.spaceIconLabel

            Loading {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.busy
            }
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                size: Kit.Spec.iconSmall
                name: "lock"
                color: row.look.textTertiary
                visible: root.locked && !root.busy
            }
            Sectors {
                anchors.verticalCenter: parent.verticalCenter
                width: Kit.Spec.loadingWidth
                height: Kit.Spec.loadingHeight
                gap: Kit.Spec.loadingGap
                value: root.level
                visible: root.level >= 0 && !root.busy
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeLabelPointer
                font.pixelSize: Kit.Spec.monoField * grow
                font.letterSpacing: 0
                color: row.look.textSecondary
                text: Math.round(root.level * 100)
                visible: root.numbered && root.level >= 0 && !root.busy
            }
        }
    }
    Item {
        id: under
        x: Livery.spaceControls
        y: row.height
        width: parent.width - 2 * x
        implicitHeight: childrenRect.height
        visible: root.open
    }
}
