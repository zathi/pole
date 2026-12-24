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
    property bool low: false
    readonly property bool onTile: QsWindow.window?.onTile ?? false // or on the island's black

    readonly property real pinWide: (body.width - (Spec.pins - 1) * Spec.pinGap) / Spec.pins
    readonly property bool untold: view.nothing && !view.summing && view.query.trim() !== ""
    readonly property real gap: Kit.Spec.menuGap

    // where everything goes, in the body: each row by its result's key, the name over
    // each group by its own, and how high it all is
    readonly property var plan: {
        const rows = {}, heads = {};
        let y = view.pinning ? pins.implicitHeight + gap : view.summing ? sheet.implicitHeight + gap : untold ? Kit.Spec.paletteRow + gap : 0;
        view.results.forEach((result, i) => {
            if (result.group !== "" && result.group !== view.results[i - 1]?.group) {
                heads[result.group + (result.group in heads ? i : "")] = { i, title: result.group, x: 0, y, width: body.width, height: Kit.Spec.paletteLabel };
                y += Kit.Spec.paletteLabel + gap;
            }
            const height = result.picture ? Spec.imageRow : Kit.Spec.paletteRow;
            rows[result.key] = { i, result, x: 0, y, width: body.width, height };
            y += height + gap;
        });
        return { rows, heads, height: Math.max(0, y - gap) };
    }
    // of the selected one, in what scrolls
    readonly property var spot: {
        if (view.pin >= 0)
            return { x: body.x + pins.row.x + view.pin * (pinWide + Spec.pinGap), y: body.y + pins.row.y, width: pinWide, height: Spec.pinHeight, radius: Spec.pinRadius };
        const row = plan.rows[view.result?.key];
        return row ? { x: body.x, y: body.y + row.y, width: row.width, height: row.height, radius: Livery.radiusControl } : null;
    }
    // nothing pinned and nothing recent: only the field and its keys
    readonly property real whole: plan.height > 0 ? plan.height + 2 * Kit.Spec.menuPadding : 0
    readonly property real tall: Math.min(whole, 2 * Kit.Spec.menuPadding + 2 * Kit.Spec.paletteLabel
        + (view.pinning ? pins.implicitHeight : 0) + Kit.Spec.menuVisible * (Kit.Spec.paletteRow + Kit.Spec.menuGap))

    // the rows it opens with come one by one, once the shape has its size
    function stagger(i: int): int {
        return Motion.morph + i * Motion.ms(Spec.stagger);
    }
    // of what was opened, from the top
    function middleOf(what: string): real {
        const at = scroll.running ? scroll.to : list.contentY;
        return column.y + list.y + (what === "sum" || !spot ? tall / 2 : Math.max(0, Math.min(tall, spot.y + spot.height / 2 - at)));
    }

    Rows {
        id: kept
        plan: root.plan.rows
    }
    Rows {
        id: heads
        plan: root.plan.heads
    }

    // each step from where the last one was going
    function reveal(top: real, bottom: real): void {
        const from = scroll.running ? scroll.to : list.contentY;
        const to = Math.max(0, top < from ? top : Math.max(from, bottom - tall));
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
            const x = p.x - body.x - pins.row.x, y = p.y - body.y - pins.row.y;
            const i = Math.floor(x / (pinWide + Spec.pinGap));
            if (y >= 0 && y < Spec.pinHeight) {
                if (i >= 0 && i < Apps.pinned.length && x - i * (pinWide + Spec.pinGap) < pinWide)
                    view.pin = i;
                return;
            }
        }
        for (let i = 0; i < rows.count; i++) {
            const row = rows.itemAt(i);
            if (row.leaving || p.y - body.y < row.y || p.y - body.y >= row.y + row.height)
                continue;
            if (view.pin >= 0 || row.spot.i !== view.current)
                view.select(row.spot.i);
            return;
        }
    }

    implicitHeight: field.height + tall + footer.height + 2 * Kit.Spec.line

    Connections {
        target: root.view

        function onWent(i: int): void {
            if (i < 0) {
                root.reveal(0, 0);
                return;
            }
            // the first shows what is above it, and the last what is below
            const row = root.plan.rows[root.view.results[i].key], head = i === 0 || root.view.results[i].group !== root.view.results[i - 1].group;
            const top = body.y + row.y - (head ? Kit.Spec.paletteLabel + root.gap : 0);
            root.reveal(i === 0 && !root.view.pinning ? 0 : top, i === root.view.results.length - 1 ? root.whole : body.y + row.y + row.height);
        }
        function onQueryChanged(): void { root.reveal(0, 0); }
    }

    Item {
        id: column
        y: root.low ? root.implicitHeight - height : 0 // the field stays, over the dock
        width: parent.width
        height: field.height + Kit.Spec.line + list.height + Kit.Spec.line + footer.height
        opacity: root.view.last

        Item {
            id: field
            y: root.low ? list.height + Kit.Spec.line : 0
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
            y: root.low ? list.height : field.height
            width: parent.width
            height: Kit.Spec.line
            color: Livery.lineSubtle
            visible: !root.low || list.height > 0
        }

        ScrollArea {
            id: list
            y: root.low ? 0 : field.height + Kit.Spec.line
            width: parent.width
            height: root.tall
            contentHeight: root.whole
            onMovementStarted: scroll.stop()

            Behavior on height { enabled: kept.settled; Morph {} }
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

            // under everything: the plates of the pinned apps, on the island's black, then the highlight
            Item {
                x: body.x + pins.row.x
                y: body.y + pins.row.y
                opacity: pins.opacity
                visible: pins.visible && !root.onTile

                Repeater {
                    model: Apps.pinned.length

                    Rectangle {
                        required property int index
                        x: index * (width + Spec.pinGap)
                        width: root.pinWide
                        height: Spec.pinHeight
                        radius: Spec.pinRadius
                        color: Livery.bgGroup
                    }
                }
            }
            Highlight {
                onTile: root.onTile
                place: root.view.summing ? null : root.spot
                gliding: kept.settled
                color: root.view.chosen !== "" && root.view.pin < 0 ? Livery.bgInverse : Livery.bgHover
            }

            Item {
                id: body
                x: Kit.Spec.menuPadding
                y: Kit.Spec.menuPadding
                width: list.width - 2 * x

                Pins {
                    id: pins
                    width: parent.width
                    opacity: root.view.pinning ? root.view.pin >= 0 ? 1 : root.view.others : 0
                    visible: opacity > 0
                    enabled: root.view.pinning
                    onTile: root.onTile
                    numbers: root.view.ctrl
                    focusItem: root.view.field
                    onChosen: i => root.view.openPin(i)
                    Fading on opacity { enabled: kept.settled && root.view.chosen === "" }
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
                    opacity: root.view.others
                    visible: root.untold
                }
                Repeater {
                    model: heads.model

                    Listed {
                        id: head
                        rows: heads
                        wait: heads.settled ? Motion.ms(Spec.rowWait) : root.stagger(spot.i)
                        opacity: shown * root.view.others

                        SmallLabel {
                            x: Kit.Spec.menuItemPadding
                            height: parent.height
                            text: head.spot.title
                        }
                    }
                }
                Repeater {
                    id: rows
                    model: kept.model

                    // there can be many: each is made once it is near the view
                    Listed {
                        id: slot

                        readonly property int number: root.view.offset + spot.i + 1
                        readonly property bool selected: !leaving && root.view.pin < 0 && root.view.result?.key === modelData
                        readonly property bool chosen: root.view.chosen === modelData
                        readonly property bool near: selected
                            || body.y + spot.y + spot.height > list.contentY - root.tall / 2 && body.y + spot.y < list.contentY + 1.5 * root.tall

                        rows: kept
                        wait: kept.settled ? Motion.ms(Spec.rowWait) : root.stagger(spot.i)
                        opacity: shown * (chosen ? 1 : root.view.others)
                        onSelectedChanged: if (selected) root.view.marked = row.item

                        Loader {
                            id: row

                            readonly property bool near: slot.near

                            anchors.fill: parent
                            active: false
                            onNearChanged: if (near) active = true
                            Component.onCompleted: if (near) active = true
                            onLoaded: if (slot.selected) root.view.marked = item

                            sourceComponent: ResultRow {
                                focusItem: root.view.field
                                onTile: root.onTile
                                result: slot.spot.result
                                query: result.picture ? root.view.words.replace(/^wallpapers?\s*/i, "") : root.view.words
                                selected: slot.selected
                                chosen: slot.chosen
                                number: root.view.ctrl && slot.number <= Spec.numbered ? String(slot.number) : ""
                                onClicked: root.view.use(slot.spot.i)
                                onConfirmed: root.view.confirm(result)
                            }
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
            y: parent.height - height
            width: parent.width
            height: Kit.Spec.paletteFooter
        }
    }
}
