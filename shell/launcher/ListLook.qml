import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.launcher

// The launcher in one piece: the field, a line, the list, a line and the keys.
Item {
    id: root

    required property var view // View.qml
    readonly property alias slot: place // of the field
    property bool arriving: true // the rows come in after the island has its size

    // each step from where the last one was going
    function reveal(top: real, bottom: real): void {
        const from = scroll.running ? scroll.to : list.contentY;
        const to = Math.max(0, top < from ? top : Math.max(from, bottom - list.height));
        if (to === from)
            return;
        scroll.stop();
        scroll.to = to;
        scroll.start();
    }
    // the item under the pointer, once the pointer itself moves: not when the list
    // moves under it, nor where it already was when this opened
    function point(at: point): void {
        const p = list.contentItem.mapFromItem(list, at.x, at.y);
        if (view.pinning) {
            const x = p.x - body.x - pins.x - pins.row.x, y = p.y - body.y - pins.y - pins.row.y;
            const plate = y >= 0 && y < pins.row.height ? pins.row.childAt(x, y) : null;
            for (let i = 0; plate && i < Apps.pinned.length; i++) {
                if (pins.itemAt(i) === plate && view.pin !== i) {
                    view.gliding = true;
                    view.pin = i;
                }
            }
            if (plate)
                return;
        }
        const slot = body.childAt(p.x - body.x, p.y - body.y);
        if (slot?.row && slot.index !== undefined && p.y - body.y >= slot.y + slot.row.y && (view.pin >= 0 || slot.index !== view.current))
            view.select(slot.index);
    }

    implicitHeight: column.implicitHeight

    Connections {
        target: root.view

        function onWent(i: int): void {
            if (i < 0) {
                root.reveal(0, 0);
                return;
            }
            // the first shows what is above it, and the last what is below
            const slot = rows.itemAt(i), top = i === 0 && !root.view.pinning ? 0 : body.y + slot.y;
            root.reveal(top, i === root.view.results.length - 1 ? list.contentHeight : body.y + slot.y + slot.height);
        }
    }
    Timer {
        running: true
        interval: Motion.morph + Motion.ms(Spec.stagger) * Spec.numbered + Motion.fade
        onTriggered: root.arriving = false
    }

    Item {
        id: column
        width: parent.width
        implicitHeight: field.height + Kit.Spec.line + list.height + Kit.Spec.line + footer.height

        Item {
            id: field
            y: root.view.low ? list.height + Kit.Spec.line : 0
            width: parent.width
            height: Kit.Spec.paletteField

            Icon {
                id: glass
                x: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                color: Livery.textTertiary
            }
            Item {
                id: place
                anchors.left: glass.right
                anchors.right: tail.left
                anchors.margins: Livery.spaceControls
                height: parent.height
            }
            Row {
                id: tail
                anchors.right: parent.right
                anchors.rightMargin: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter

                Loading {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Files.looking
                }
            }
        }
        Rectangle {
            y: root.view.low ? list.height : field.height
            width: parent.width
            height: Kit.Spec.line
            color: Livery.lineSubtle
            visible: !root.view.low || list.height > 0
        }

        ScrollArea {
            id: list
            y: root.view.low ? 0 : field.height + Kit.Spec.line
            width: parent.width
            height: Math.min(contentHeight, 2 * Kit.Spec.menuPadding + 2 * Kit.Spec.paletteLabel
                + (root.view.pinning ? pins.height : 0) + Kit.Spec.menuVisible * (Kit.Spec.paletteRow + Kit.Spec.menuGap))
            // nothing pinned and nothing recent: only the field and its keys
            contentHeight: body.implicitHeight > 0 ? body.implicitHeight + 2 * Kit.Spec.menuPadding : 0
            onMovementStarted: scroll.stop()

            Glide {
                id: scroll
                target: list
                property: "contentY"
            }
            HoverHandler {
                property point last: Qt.point(-1, -1)
                target: null
                onPointChanged: {
                    const now = point.scenePosition;
                    const moved = last.x >= 0 && (now.x !== last.x || now.y !== last.y);
                    last = Qt.point(now.x, now.y);
                    if (hovered && moved)
                        root.point(list.mapFromItem(null, now.x, now.y));
                }
            }

            // under everything: the plates of the pinned apps, then the highlight
            Repeater {
                model: root.view.pinning ? Apps.pinned.length : 0

                Rectangle {
                    required property int index
                    x: body.x + pins.x + pins.row.x + index * (width + Spec.pinGap)
                    y: body.y + pins.y + pins.row.y
                    width: (pins.width - (Spec.pins - 1) * Spec.pinGap) / Spec.pins
                    height: Spec.pinHeight
                    radius: Spec.pinRadius
                    color: Livery.bgGroup
                }
            }
            Highlight {
                id: mark
                within: list.contentItem
                target: root.view.pin >= 0 ? pins.itemAt(root.view.pin) : root.view.marked
                gliding: root.view.gliding
                visible: root.view.result !== null && !root.view.summing
            }

            Column {
                id: body
                x: Kit.Spec.menuPadding
                y: Kit.Spec.menuPadding
                width: list.width - 2 * x
                spacing: Kit.Spec.menuGap

                Pins {
                    id: pins
                    width: parent.width
                    visible: root.view.pinning
                    numbers: root.view.ctrl
                    focusItem: root.view.field
                    onChosen: app => root.view.open(Search.appResult(app))
                }
                Answer {
                    id: sheet
                    width: parent.width
                    solution: root.view.sum
                    visible: root.view.summing
                }
                Label {
                    x: Kit.Spec.menuItemPadding
                    height: Kit.Spec.paletteRow
                    color: Livery.textBody
                    text: root.view.message
                    visible: root.view.nothing && !root.view.summing && root.view.query.trim() !== ""
                }
                Repeater {
                    id: rows
                    // a row stays while its result does: made again, it would forget that it is held
                    model: ScriptModel {
                        values: root.view.results
                        objectProp: "key"
                    }

                    Column {
                        id: slot

                        required property int index
                        required property var modelData
                        property alias row: row
                        readonly property int number: root.view.offset + index + 1

                        width: body.width
                        spacing: Kit.Spec.menuGap

                        SmallLabel {
                            x: Kit.Spec.menuItemPadding
                            height: Kit.Spec.paletteLabel
                            text: slot.modelData.group
                            visible: text !== "" && text !== root.view.results[slot.index - 1]?.group
                        }
                        // there can be many: each is made once it is near the view. Before
                        // the slots are laid out, none can be higher than this
                        Loader {
                            id: row

                            readonly property real above: Math.max(slot.y, slot.index * (Kit.Spec.paletteRow + Kit.Spec.menuGap))
                            readonly property bool near: selected
                                || above + slot.height > list.contentY - list.height / 2 && above < list.contentY + 1.5 * list.height
                            readonly property bool selected: root.view.pin < 0 && slot.index === root.view.current

                            width: parent.width
                            height: slot.modelData.picture ? Spec.imageRow : Kit.Spec.paletteRow
                            onNearChanged: if (near) active = true
                            onSelectedChanged: if (selected) root.view.marked = item
                            active: false
                            Component.onCompleted: if (near) active = true

                            sourceComponent: ResultRow {
                                focusItem: root.view.field
                                result: slot.modelData
                                query: slot.modelData.picture ? root.view.words.replace(/^wallpapers?\s*/i, "") : root.view.words
                                marked: true
                                selected: row.selected
                                Component.onCompleted: if (selected) root.view.marked = this
                                number: root.view.ctrl && slot.number <= Spec.numbered ? String(slot.number) : ""
                                onClicked: root.view.use(slot.index)
                                onConfirmed: { root.view.done(); result.run(); }
                            }
                        }

                        SequentialAnimation {
                            running: true
                            PropertyAction { target: slot; property: "opacity"; value: root.arriving ? 0 : 1 }
                            PauseAnimation { duration: root.arriving ? Motion.morph + slot.index * Motion.ms(Spec.stagger) : 0 }
                            NumberAnimation { target: slot; property: "opacity"; to: 1; duration: root.arriving ? Motion.fade : 0 }
                        }
                    }
                }
            }
        }

        Rectangle {
            y: footer.y - height
            width: parent.width
            height: Kit.Spec.line
            color: Livery.lineSubtle
        }
        Footer {
            id: footer
            view: root.view
            y: parent.implicitHeight - height
            width: parent.width
            height: Kit.Spec.paletteFooter
        }
    }
}
