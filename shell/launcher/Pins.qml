import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// The pinned apps, on ctrl 1 to 5.
Column {
    id: root

    property bool numbers: false // ctrl is down
    property Item focusItem

    signal chosen(var app)

    spacing: Kit.Spec.menuGap

    Item {
        width: parent.width
        height: Kit.Spec.paletteLabel

        SmallLabel {
            x: Kit.Spec.menuItemPadding
            anchors.verticalCenter: parent.verticalCenter
            text: "pinned"
        }
        Keycap {
            anchors.right: parent.right
            anchors.rightMargin: Kit.Spec.menuItemPadding
            anchors.verticalCenter: parent.verticalCenter
            text: Apps.pinned.length > 1 ? `ctrl 1–${Apps.pinned.length}` : "ctrl 1"
        }
    }
    Row {
        spacing: Spec.pinGap

        Repeater {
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
                onClicked: root.chosen(modelData)

                Rectangle {
                    anchors.fill: parent
                    radius: pin.radius
                    color: pin.surface(Livery.bgGroup)
                }
                Column {
                    anchors.centerIn: parent
                    spacing: Livery.spaceIconLabel

                    AppIcon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Spec.pinIcon
                        height: Spec.pinIcon
                        name: pin.modelData.icon || "?"
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(implicitWidth, pin.width - 2 * Livery.spaceIconLabel)
                        elide: Text.ElideRight
                        type: Livery.typeCaptionPointer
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
