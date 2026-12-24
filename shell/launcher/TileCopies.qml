import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// The clipboard in tiles: what is pinned, and what is recent.
Tiles {
    id: root

    required property var view // ClipboardView.qml
    readonly property alias clear: clear

    readonly property int pinned: view.copies.filter(c => c.pinned).length

    Connections {
        target: root.view

        function onWent(i: int): void {
            const second = root.pinned > 0 && i >= root.pinned;
            const tile = groups.itemAt(second ? 1 : 0), at = second ? i - root.pinned : i;
            const row = tile.rows.itemAt(at), top = tile.y + row.parent.y + row.y;
            root.list.reveal(at === 0 ? tile.y : top, at === tile.modelData.copies.length - 1 ? tile.y + tile.height : top + row.height);
        }
    }

    tail: Label {
        anchors.verticalCenter: parent?.verticalCenter
        type: Livery.typeLabelPointer
        font.pixelSize: Kit.Spec.monoField * grow
        font.letterSpacing: 0
        color: Livery.textSecondary
        text: root.view.count
        visible: root.view.copies.length > 0
    }
    foot: [
        CopyHints {
            x: Livery.spacePanel
            anchors.verticalCenter: parent?.verticalCenter
            copy: root.view.copy
            room: (clear.visible ? clear.x - Livery.spaceControls : (parent?.width ?? 0) - Livery.spacePanel) - x
        },
        ClearButton {
            id: clear
            field: root.view.field
            anchors.right: parent?.right
            anchors.rightMargin: Livery.spaceIconLabel
            anchors.verticalCenter: parent?.verticalCenter
        }
    ]

    whole: column.implicitHeight

    Column {
        id: column
        width: parent.width
        spacing: Spec.tileGap

        Tile {
            width: root.width
            height: Spec.tileRow
            visible: root.view.copies.length === 0

            TileHead {
                x: Livery.spaceControls
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 2 * x
                text: root.view.message
            }
        }
        Repeater {
            id: groups
            model: [{ title: "Pinned", from: 0, copies: root.view.copies.slice(0, root.pinned) },
                { title: "Recent", from: root.pinned, copies: root.view.copies.slice(root.pinned) }].filter(g => g.copies.length > 0)

            Tile {
                id: tile

                required property var modelData
                readonly property alias rows: rows

                width: root.width
                height: inside.height + Spec.tileHeadTop + Livery.spaceControls

                Column {
                    id: inside
                    x: Livery.spaceControls
                    y: Spec.tileHeadTop
                    width: parent.width - 2 * x
                    spacing: Spec.tileRows

                    TileHead {
                        width: parent.width
                        text: tile.modelData.title
                    }
                    Repeater {
                        id: rows
                        model: tile.modelData.copies

                        CopyRow {
                            required property var modelData
                            required property int index

                            large: true
                            width: inside.width
                            focusItem: root.view.field
                            copy: modelData
                            query: root.view.field.text.trim()
                            selected: tile.modelData.from + index === root.view.current
                            onClicked: root.view.paste(modelData)
                        }
                    }
                }
            }
        }
    }
}
