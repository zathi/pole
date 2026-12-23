import QtQuick
import Quickshell
import qs
import qs.kit
import qs.services
import qs.launcher

// The launcher in tiles: one for each pinned app and one for each group of results.
Tiles {
    id: root

    required property var view // View.qml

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
                all.push({ key: `${result.group} ${all.filter(g => g.title === result.group).length}`, title: result.group, from: i, results: [result] });
        });
        return all;
    }

    low: view.low
    onPointed: (x, y) => {
        const over = body.childAt(x, y);
        if (over === pins) {
            const pin = pins.childAt(x - pins.x, y - pins.y);
            if (pin?.number && view.pin !== pin.number - 1)
                view.pin = pin.number - 1;
        } else if (over?.indexAt) {
            const at = over.indexAt(x - over.x, y - over.y);
            if (at >= 0 && (view.pin >= 0 || at !== view.current))
                view.select(at);
        }
    }

    Connections {
        target: root.view

        function onWent(i: int): void {
            if (i < 0) {
                root.reveal(0, 0);
                return;
            }
            const g = root.groups.findIndex(g => i >= g.from && i < g.from + g.results.length);
            const tile = groups.itemAt(g), at = i - root.groups[g].from;
            // the first ones show what is above them, and the last ones what is below
            const top = i === 0 && !root.view.pinning ? 0 : at < tile.across ? tile.y : tile.y + tile.topOf(at);
            const last = tile.topOf(at) === tile.topOf(tile.results.length - 1);
            root.reveal(top, tile.y + (last ? tile.height : tile.topOf(at) + tile.tall));
        }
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

        readonly property int columns: Math.max(Spec.tilePins, Apps.pinned.length)

        spacing: Spec.tileGap
        visible: root.view.pinning

        Repeater {
            model: Apps.pinned

            TilePin {
                required property var modelData
                required property int index

                app: modelData
                number: index + 1
                width: (root.width - (pins.columns - 1) * Spec.tileGap) / pins.columns
                focusItem: root.view.field
                selected: root.view.pin === index
                onClicked: root.view.open(Search.appResult(modelData))
            }
        }
    }
    Repeater {
        id: groups
        model: ScriptModel {
            values: root.groups
            objectProp: "key"
        }

        TileGroup {
            required property var modelData

            view: root.view
            list: root.list
            title: modelData.title
            results: modelData.results
            from: modelData.from
            width: root.width
            height: implicitHeight
        }
    }
    Tile {
        width: root.width
        height: sheet.implicitHeight
        visible: root.view.summing

        Answer {
            id: sheet
            width: parent.width
            large: true
            solution: root.view.sum
        }
    }
}
