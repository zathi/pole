import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.stage
import qs.launcher

// The launcher in tiles, on the stage of the Mod panel, with its field: one for each
// pinned app and one for each group of results. What is listed is over the tiles, not in
// them: while you type the first tile stays the first, whatever its group is, and a row
// can go from one to another.
Act {
    id: root

    // ── what the stage asks of it ────────────────────────────────────────
    keys: view.ears
    hint: "Apps, files, settings, actions"
    busy: Files.looking
    // what shows of each tile, and the keys, which come from behind the list
    rects: {
        const all = [], list = listTop;
        const add = (key, x, y, width, height) => {
            const top = Math.max(0, y - scrolled), tall = Math.min(y - scrolled + height, body.shown) - top;
            if (tall > 0)
                all.push({ key, x, y: list + top, width, height: tall });
        };
        if (view.pinning)
            Apps.pinned.forEach((app, i) => add("pin " + (i + 1), i * (pinWide + Spec.tileGap), 0, pinWide, Spec.tilePin));
        for (const key in plan.tiles)
            add(key, 0, plan.tiles[key].y, width, plan.tiles[key].height);
        all.push({ key: "foot", x: 0, y: list + (body.shown > 0 ? body.shown + Spec.tileGap : 0), width, height: Spec.tileFoot, under: true });
        return all;
    }
    readonly property bool still: stage?.still ?? false

    // The list scrolls under the tiles' places only while nothing else moves; then they
    // follow it at once. Otherwise they go to where it is going.
    property real scrolled: 0
    function follow(): void {
        sliding = still;
        scrolled = still ? body.at : body.resting;
        sliding = false;
    }
    onStillChanged: follow()

    readonly property real listTop: Spec.tileTop + Spec.tileGap // of the list

    // where the tiles are now, all but the keys', and what holds them
    readonly property var rooms: still || !stage ? [] : rects.filter(r => !r.under).map(r => cut(r.key)).filter(r => r.width > 0)
    readonly property rect room: {
        if (still || !stage)
            return Qt.rect(0, 0, width, height);
        if (rooms.length === 0)
            return Qt.rect(0, 0, 0, 0);
        const x = Math.min(...rooms.map(r => r.x)), y = Math.min(...rooms.map(r => r.y));
        return Qt.rect(x, y, Math.max(...rooms.map(r => r.x + r.width)) - x, Math.max(...rooms.map(r => r.y + r.height)) - y);
    }
    // What is listed is over whichever tile is there, so it is cut by those: they are not
    // as wide as it on their way
    component Cut: Item {
        id: piece

        property Item over: parent // its place is in the list
        property real from: over.y // and of that, what is drawn
        property real tall: over.height
        default property alias content: inside.data
        readonly property var under: {
            const top = root.listTop + from - body.at, bottom = top + tall;
            return root.rooms.filter(r => r.y < bottom && r.y + r.height > top);
        }
        readonly property bool whole: root.still || under.length > 0 && under.every(r => r.x < 1 && r.x + r.width > root.width - 1)

        x: whole || !under.length ? 0 : Math.min(...under.map(r => r.x)) - over.x
        width: whole ? over.width : under.length ? Math.max(...under.map(r => r.x + r.width)) - over.x - x : 0
        height: over.height
        clip: !whole

        Item {
            id: inside
            x: -piece.x
            width: piece.over.width
            height: piece.over.height
        }
    }

    // ── what was typed ───────────────────────────────────────────────────
    readonly property bool ready: here && (stage ?? null) !== null
    onReadyChanged: {
        if (ready) {
            view.renew();
            body.rewind();
            // it came by typing, or with what was left the last time
            if (!stage.typed)
                view.write(Typed.text, Typed.cursor);
            view.query = stage.field.text;
        } else if (view.chosen !== "") {
            Typed.keep("", 0);
        } else {
            Typed.keep(stage.field.text, stage.field.cursorPosition);
        }
    }
    Connections {
        target: root.stage?.field ?? null
        // with nothing left of what was typed on the panel, that comes back: what is
        // listed leaves as it is
        function onTextChanged(): void {
            const text = root.stage.field.text;
            if (root.ready && !(root.stage.typed && text === ""))
                root.view.query = text;
        }
    }

    readonly property View view: View {
        parent: root
        field: root.stage?.field ?? null
        awake: root.here || root.shown > 0
        grid: true
        onDone: {
            root.anchor = root.placeOf(chosen);
            root.done();
        }
    }
    // of what was opened
    function placeOf(what: string): rect {
        if (what === "sum" || !spot)
            return Qt.rect(0, listTop, width, body.shown);
        const top = Math.max(0, Math.min(body.shown - spot.height, spot.y - body.resting));
        return Qt.rect(spot.x, listTop + top, spot.width, spot.height);
    }

    // ── what is listed ───────────────────────────────────────────────────
    width: stage?.width ?? 0
    height: stage?.height ?? 0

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

    Connections {
        target: root.view

        // the first ones show what is above them, and the last ones what is below
        function onWent(i: int): void {
            const row = root.plan.rows[root.view.results[i]?.key];
            if (row)
                body.reveal(i === 0 && !root.view.pinning ? 0 : row.first, row.last);
            else
                body.reveal(0, 0);
        }
        function onQueryChanged(): void { body.reveal(0, 0); }
    }
    Rows {
        id: kept
        awake: root.view.awake
        plan: root.plan.rows
    }
    Rows {
        id: heads
        awake: root.view.awake
        plan: root.plan.heads
    }

    Item {
        x: root.room.x
        y: root.room.y
        width: root.room.width
        height: root.room.height
        clip: !root.still

        TileList {
            id: body

            x: -root.room.x
            y: root.listTop - root.room.y
            width: root.width
            whole: root.plan.height
            settled: kept.settled
            onAtChanged: if (root.still) root.follow()
            onRestingChanged: if (!root.still) root.follow()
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
                        bare: !root.still || !root.here
                        selected: root.view.pin === index
                        onClicked: root.view.openPin(index)
                    }
                }
            }
            Repeater {
                model: Object.keys(root.plan.tiles).length

                Tile {
                    required property int index
                    readonly property var place: root.plan.tiles["tile " + (index + 1)]

                    y: place?.y ?? 0
                    width: root.width
                    height: place?.height ?? 0
                    bare: !root.still || !root.here
                }
            }
            Item {
                width: root.width
                height: root.plan.height

                Cut {
                    from: mark.y
                    tall: mark.height

                    Highlight {
                        id: mark
                        onTile: true
                        place: root.spot
                        gliding: kept.settled
                        color: root.ringed ? "transparent" : root.view.chosen !== "" ? Livery.bgInverse : Livery.bgHover
                    }
                }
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

                    Cut {
                        TileHead {
                            width: parent.width
                            text: head.spot.title ?? ""
                        }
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
                        || spot.y + spot.height > body.at - body.shown / 2 && spot.y < body.at + 1.5 * body.shown

                    rows: kept
                    opacity: shown * (chosen ? 1 : root.view.others)
                    onSelectedChanged: if (selected) root.view.marked = row.item

                    Cut {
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
            Item {
                x: mark.x
                y: mark.y
                width: mark.width
                height: mark.height

                Ring {
                    radius: mark.radius
                    visible: mark.visible && root.ringed
                }
            }
        }
    }

    // the keys, on their tile
    Item {
        id: foot

        readonly property rect rest: {
            const place = root.rects[root.rects.length - 1];
            return Qt.rect(place.x, place.y, place.width, place.height);
        }
        readonly property rect now: root.still || !root.stage ? rest : root.cut("foot")
        // the words come once it is out from behind the list
        readonly property real out: root.still ? 1 : Math.max(0, Math.min(1, (now.y - root.room.y - root.room.height + Spec.tileFootHides) / Spec.tileFootShows))

        x: now.x
        y: now.y
        width: now.width
        height: now.height
        clip: !root.still

        MouseArea { anchors.fill: parent }
        Tile {
            anchors.fill: parent
            bare: !root.still || !root.here
        }
        Footer {
            x: foot.rest.x - foot.now.x
            width: foot.rest.width
            height: foot.rest.height
            opacity: foot.out
            large: true
            view: root.view
        }
    }
}
