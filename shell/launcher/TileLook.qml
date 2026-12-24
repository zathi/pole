import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.launcher

// The launcher in tiles: one for each pinned app and one for each group of results. What
// is listed is over the tiles, not in them: while you type the first tile stays the
// first, whatever its group is, and a row can go from one to another.
Tiles {
    id: root

    required property var view // View.qml

    readonly property int columns: Math.max(Spec.tilePins, Apps.pinned.length)
    readonly property real pinWide: (width - (columns - 1) * Spec.tileGap) / columns
    // a wallpaper with its name, in the grid
    readonly property real inset: Livery.spaceControls + Livery.spaceIconLabel
    readonly property real pictureWide: (width - 2 * inset - (Spec.tileAcross - 1) * Spec.tileGap) / Spec.tileAcross
    readonly property real pictureTall: Spec.tilePicture + Spec.tileName + Livery.spaceChip
        + Math.round(Livery.typeTitlePointer.size * Livery.typeTitlePointer.lineHeight * Kit.TextSize.of(QsWindow.window))

    // of what is listed: { key, title, from, results }
    readonly property var groups: {
        if (view.query.trim() !== "" && view.nothing)
            return view.summing ? [] : [{ key: "message", title: view.message, from: 0, results: view.results }];
        const all = [];
        view.results.forEach((result, i) => {
            const last = all[all.length - 1];
            if (last?.title === result.group)
                last.results.push(result);
            else
                all.push({ key: all.some(g => g.key === result.group) ? result.group + i : result.group, title: result.group, from: i, results: [result] });
        });
        return all;
    }
    // where everything goes: each row by its result's key, each group's name by its own,
    // each tile by its number, and how high it all is. first and last are of the row's line, for what scrolls
    readonly property var plan: {
        const rows = {}, heads = {}, tiles = {};
        if (view.summing) {
            const height = sheet.implicitHeight;
            return { rows, heads, tiles: { "tile 1": { x: 0, y: 0, width, height } }, height };
        }
        let y = view.pinning ? Spec.tilePin + Spec.tileGap : 0;
        groups.forEach((group, n) => {
            const pictures = group.results[0]?.picture !== undefined;
            const across = pictures ? Spec.tileAcross : 1, lines = Math.ceil(group.results.length / across);
            const wide = pictures ? pictureWide : width - 2 * Livery.spaceControls, tall = pictures ? pictureTall : Spec.tileRow;
            const between = pictures ? Spec.tileGap : Spec.tileRows;
            const top = Spec.tileHeadTop + (group.title !== "" ? Spec.tileHead : Livery.spaceChip) + (pictures ? Spec.tilePictureTop : 0);
            const height = top + (lines > 0 ? lines * (tall + between) - between : 0) + Livery.spaceControls;
            group.results.forEach((result, i) => {
                const line = Math.floor(i / across), at = y + top + line * (tall + between);
                rows[result.key] = {
                    i: group.from + i, result, y: at, width: wide, height: tall,
                    x: pictures ? inset + i % across * (wide + Spec.tileGap) : Livery.spaceControls,
                    first: line === 0 ? y : at, last: line === lines - 1 ? y + height : at + tall
                };
            });
            tiles["tile " + (n + 1)] = { x: 0, y, width, height };
            if (group.title !== "")
                heads[group.key] = { title: group.title, x: Livery.spaceControls, y: y + Spec.tileHeadTop, width: width - 2 * Livery.spaceControls, height: Spec.tileHead };
            y += height + Spec.tileGap;
        });
        return { rows, heads, tiles, height: Math.max(0, y - Spec.tileGap) };
    }
    // of the selected one
    readonly property bool ringed: view.pin >= 0 || view.result?.picture !== undefined
    readonly property var spot: {
        if (view.pin >= 0)
            return { x: view.pin * (pinWide + Spec.tileGap), y: 0, width: pinWide, height: Spec.tilePin, radius: Livery.radiusCard };
        const row = plan.rows[view.result?.key];
        return row ? { x: row.x, y: row.y, width: row.width, height: ringed ? Spec.tilePicture : row.height, radius: Livery.radiusControlL } : null;
    }

    // of what was opened, from the top
    function middleOf(what: string): real {
        return list.y + (what === "sum" || !spot ? list.shown / 2 : Math.max(0, Math.min(list.shown, spot.y + spot.height / 2 - resting)));
    }

    low: view.low
    whole: plan.height
    onPointed: (x, y) => {
        if (view.pinning && y < Spec.tilePin) {
            const i = Math.floor(x / (pinWide + Spec.tileGap));
            if (y >= 0 && i >= 0 && i < Apps.pinned.length && x - i * (pinWide + Spec.tileGap) < pinWide)
                view.pin = i;
            return;
        }
        for (let i = 0; i < rows.count; i++) {
            const row = rows.itemAt(i);
            if (row.leaving || x < row.x || x >= row.x + row.width || y < row.y || y >= row.y + row.height)
                continue;
            if (view.pin >= 0 || row.spot.i !== view.current)
                view.select(row.spot.i);
            return;
        }
    }

    Connections {
        target: root.view

        // the first ones show what is above them, and the last ones what is below
        function onWent(i: int): void {
            const row = root.plan.rows[root.view.results[i]?.key];
            if (row)
                root.reveal(i === 0 && !root.view.pinning ? 0 : row.first, row.last);
            else
                root.reveal(0, 0);
        }
        function onQueryChanged(): void { root.reveal(0, 0); }
    }
    Rows {
        id: kept
        plan: root.plan.rows
    }
    Rows {
        id: heads
        plan: root.plan.heads
    }
    Rows {
        id: tiles
        plan: root.plan.tiles
    }

    tail: Loading {
        anchors.verticalCenter: parent?.verticalCenter
        visible: Files.looking
    }
    foot: Footer {
        anchors.fill: parent
        large: true
        view: root.view
    }

    Row {
        id: pins
        spacing: Spec.tileGap
        opacity: root.view.pinning ? 1 : 0
        visible: opacity > 0
        enabled: root.view.pinning
        Fading on opacity { enabled: kept.settled }

        Repeater {
            model: Apps.pinned

            TilePin {
                required property var modelData
                required property int index

                app: modelData
                number: index + 1
                width: root.pinWide
                focusItem: root.view.field
                selected: root.view.pin === index
                onClicked: root.view.openPin(index)
            }
        }
    }
    Repeater {
        model: tiles.model

        Listed {
            rows: tiles
            Tile { anchors.fill: parent }
        }
    }
    Highlight {
        id: mark
        place: root.spot
        gliding: kept.settled
        color: root.ringed ? "transparent" : root.view.chosen !== "" ? Livery.bgInverse : Livery.bgHover
    }
    Answer {
        id: sheet
        width: parent.width
        large: true
        solution: root.view.sum
        opacity: root.view.summing ? 1 : 0
        visible: root.view.summing
        Fading on opacity { enabled: kept.settled }
    }
    Repeater {
        model: heads.model

        Listed {
            id: head
            rows: heads
            opacity: shown * root.view.others

            TileHead {
                width: parent.width
                text: head.spot.title ?? ""
            }
        }
    }
    // there can be many: each is made once it is near the view
    Repeater {
        id: rows
        model: kept.model

        Listed {
            id: slot

            readonly property int number: root.view.offset + spot.i + 1
            readonly property string key: root.view.ctrl && number <= Spec.numbered ? String(number) : ""
            readonly property bool selected: !leaving && root.view.pin < 0 && root.view.result?.key === modelData
            readonly property bool chosen: root.view.chosen === modelData
            readonly property bool near: selected
                || spot.y + spot.height > root.list.contentY - root.list.shown / 2 && spot.y < root.list.contentY + 1.5 * root.list.shown

            rows: kept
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
                sourceComponent: slot.spot.result.picture !== undefined ? picture : line
            }
            Component {
                id: line
                ResultRow {
                    large: true
                    focusItem: root.view.field
                    result: slot.spot.result
                    query: root.view.words
                    selected: slot.selected
                    chosen: slot.chosen
                    number: slot.key
                    onClicked: root.view.use(slot.spot.i)
                    onConfirmed: root.view.confirm(result)
                }
            }
            Component {
                id: picture
                TilePicture {
                    focusItem: root.view.field
                    result: slot.spot.result
                    query: root.view.words.replace(/^wallpapers?\s*/i, "")
                    selected: slot.selected
                    number: slot.key
                    onClicked: root.view.use(slot.spot.i)
                }
            }
        }
    }
    Ring {
        anchors.fill: mark
        radius: mark.radius
        visible: mark.visible && root.ringed
    }
}
