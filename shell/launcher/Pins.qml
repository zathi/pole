import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// The pinned apps, on ctrl 1 to 5. The plates under them are the view's, so the
// highlight can slide between a plate and its icon.
Column {
    id: root

    property bool numbers: false // ctrl is down
    property bool onTile: false // no plates: each icon has a circle of its own
    property Item focusItem
    readonly property alias row: row

    function itemAt(i: int): Item {
        return pins.itemAt(i);
    }

    signal chosen(int i)

    spacing: Kit.Spec.menuGap

    Item {
        width: parent.width
        height: Kit.Spec.paletteLabel

        SmallLabel {
            x: Kit.Spec.menuItemPadding
            anchors.verticalCenter: parent.verticalCenter
            text: "Pinned"
        }
        Keycap {
            anchors.right: parent.right
            anchors.rightMargin: Kit.Spec.menuItemPadding
            anchors.verticalCenter: parent.verticalCenter
            text: Apps.pinned.length > 1 ? `Ctrl 1–${Apps.pinned.length}` : "Ctrl 1"
        }
    }
    Row {
        id: row
        spacing: Spec.pinGap

        Repeater {
            id: pins
            model: Apps.pinned

            Control {
                id: pin

                required property var modelData
                required property int index

                width: (root.width - (Spec.pins - 1) * Spec.pinGap) / Spec.pins
                height: Spec.pinHeight
                radius: Spec.pinRadius
                focusItem: root.focusItem
                focused: false
                Accessible.role: Accessible.Button
                Accessible.name: modelData.name
                onClicked: root.chosen(index)

                Rectangle {
                    anchors.fill: parent
                    radius: pin.radius
                    color: root.onTile ? Livery.bgControl : Livery.bgGroup
                    visible: pin.held
                }
                Column {
                    anchors.centerIn: parent
                    spacing: Livery.spaceIconLabel

                    Item {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: root.onTile ? Kit.Spec.well : Spec.pinIcon
                        height: width

                        IconWell { visible: root.onTile }
                        AppIcon {
                            anchors.centerIn: parent
                            width: root.onTile ? Spec.pinWellIcon : Spec.pinIcon
                            height: width
                            name: pin.modelData.icon || "?"
                        }
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(implicitWidth, pin.width - 2 * Livery.spaceIconLabel)
                        elide: Text.ElideRight
                        type: Livery.typeBodyPointer
                        text: pin.modelData.name
                    }
                }
                Keycap {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: Livery.spaceChip
                    text: String(pin.index + 1)
                    visible: root.numbers
                }
            }
        }
    }
}
