import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// The clipboard in one piece, as the launcher is.
Item {
    id: root

    required property var view // ClipboardView.qml
    readonly property alias slot: place // of the field
    readonly property alias clear: clear
    readonly property bool onTile: QsWindow.window?.onTile ?? false // or on the island's black

    implicitHeight: column.implicitHeight

    Connections {
        target: root.view
        function onWent(i: int): void { list.show(rows.itemAt(i)); }
    }

    Column {
        id: column
        width: parent.width

        Item {
            width: parent.width
            height: Kit.Spec.paletteField

            Icon {
                id: glyph
                x: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                name: "clipboard"
                color: Livery.textTertiary
            }
            Item {
                id: place
                anchors.left: glyph.right
                anchors.right: count.left
                anchors.margins: Livery.spaceControls
                height: parent.height
            }
            Label {
                id: count
                anchors.right: parent.right
                anchors.rightMargin: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeLabelPointer
                font.pixelSize: Kit.Spec.monoField * grow
                font.letterSpacing: 0
                color: Livery.textTertiary
                text: root.view.count
                visible: root.view.copies.length > 0
            }
        }
        Rectangle {
            width: parent.width
            height: Kit.Spec.line
            color: Livery.lineSubtle
        }

        ScrollArea {
            id: list
            width: parent.width
            height: Math.min(contentHeight, 2 * Kit.Spec.menuPadding + 2 * Kit.Spec.paletteLabel
                + Kit.Spec.menuVisible * (Kit.Spec.paletteRow + Kit.Spec.menuGap))
            contentHeight: body.implicitHeight + 2 * Kit.Spec.menuPadding

            Column {
                id: body
                x: Kit.Spec.menuPadding
                y: Kit.Spec.menuPadding
                width: list.width - 2 * x
                spacing: Kit.Spec.menuGap

                Label {
                    x: Kit.Spec.menuItemPadding
                    height: Kit.Spec.paletteRow
                    color: Livery.textBody
                    text: root.view.message
                    visible: root.view.copies.length === 0
                }
                Repeater {
                    id: rows
                    model: root.view.copies

                    Column {
                        id: slot

                        required property int index
                        required property var modelData

                        width: body.width
                        spacing: Kit.Spec.menuGap

                        SmallLabel {
                            x: Kit.Spec.menuItemPadding
                            height: Kit.Spec.paletteLabel
                            text: slot.modelData.pinned ? "Pinned" : "Recent"
                            visible: root.view.copies[0].pinned && slot.modelData.pinned !== root.view.copies[slot.index - 1]?.pinned
                        }
                        CopyRow {
                            width: parent.width
                            focusItem: root.view.field
                            onTile: root.onTile
                            copy: slot.modelData
                            query: root.view.field.text.trim()
                            selected: slot.index === root.view.current
                            onClicked: root.view.paste(slot.modelData)
                        }
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: Kit.Spec.line
            color: Livery.lineSubtle
        }
        Item {
            width: parent.width
            height: Kit.Spec.paletteFooter

            CopyHints {
                x: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                copy: root.view.copy
                room: (clear.visible ? clear.x - Livery.spaceControls : parent.width - Livery.spacePanel) - x
            }
            ClearButton {
                id: clear
                field: root.view.field
                anchors.right: parent.right
                anchors.rightMargin: Livery.spaceControls
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: Livery.sizeHeightDense
            }
        }
    }
}
