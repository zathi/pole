import QtQuick
import Quickshell
import qs
import qs.kit as Kit
import qs.launcher

// The results of one group, in a tile: rows, or pictures side by side. Where each one
// goes is known before it is made, because there can be many: each is made once it is
// near the view.
Tile {
    id: root

    required property var view // View.qml
    required property var list // what scrolls
    required property string title
    required property var results
    required property int from // of the first one, in all the results

    readonly property bool pictures: results[0]?.picture !== undefined
    readonly property int across: pictures ? Spec.tileAcross : 1
    readonly property real inset: pictures ? Livery.spaceIconLabel : 0
    readonly property real between: pictures ? Spec.tileGap : Spec.tileRows
    readonly property real one: (width - 2 * Livery.spaceControls - 2 * inset - (across - 1) * Spec.tileGap) / across
    readonly property real tall: pictures ? Spec.tilePicture + Spec.tileName + Livery.spaceChip
        + Math.round(Livery.typeTitlePointer.size * Livery.typeTitlePointer.lineHeight * Kit.TextSize.of(QsWindow.window)) : Spec.tileRow
    readonly property real first: Spec.tileHeadTop + (title !== "" ? Spec.tileHead : Livery.spaceChip) + (pictures ? Spec.tilePictureTop : 0)

    // of the i-th one, in the tile
    function topOf(i: int): real {
        return first + Math.floor(i / across) * (tall + between);
    }
    // which one is there, in all the results, or -1
    function indexAt(x: real, y: real): int {
        for (let i = 0; i < results.length; i++) {
            const left = Livery.spaceControls + inset + i % across * (one + Spec.tileGap);
            if (y >= topOf(i) && y < topOf(i) + tall && x >= left && x < left + one)
                return from + i;
        }
        return -1;
    }

    readonly property int lines: Math.ceil(results.length / across)

    implicitHeight: first + (lines > 0 ? lines * (tall + between) - between : 0) + Livery.spaceControls

    TileHead {
        x: Livery.spaceControls
        y: Spec.tileHeadTop
        width: parent.width - 2 * x
        text: root.title
        visible: text !== ""
    }
    Repeater {
        // a row stays while its result does: made again, it would forget that it is held
        model: ScriptModel {
            values: root.results
            objectProp: "key"
        }

        Loader {
            id: row

            required property int index
            required property var modelData
            readonly property int at: root.from + index
            readonly property int number: root.view.offset + at + 1
            readonly property string key: root.view.ctrl && number <= Spec.numbered ? String(number) : ""
            readonly property bool selected: root.view.pin < 0 && at === root.view.current
            readonly property real above: root.y + y
            readonly property bool near: selected
                || above + height > root.list.contentY - root.list.height / 2 && above < root.list.contentY + 1.5 * root.list.height

            x: Livery.spaceControls + root.inset + index % root.across * (root.one + Spec.tileGap)
            y: root.first + Math.floor(index / root.across) * (root.tall + root.between)
            width: root.one
            height: root.tall
            onNearChanged: if (near) active = true
            onSelectedChanged: if (selected) root.view.marked = item
            onLoaded: if (selected) root.view.marked = item
            active: false
            Component.onCompleted: if (near) active = true

            sourceComponent: root.pictures ? picture : line

            Component {
                id: line
                ResultRow {
                    large: true
                    focusItem: root.view.field
                    result: row.modelData
                    query: root.view.words
                    selected: row.selected
                    number: row.key
                    onClicked: root.view.use(row.at)
                    onConfirmed: { root.view.done(); result.run(); }
                }
            }
            Component {
                id: picture
                TilePicture {
                    focusItem: root.view.field
                    result: row.modelData
                    query: root.view.words.replace(/^wallpapers?\s*/i, "")
                    selected: row.selected
                    number: row.key
                    onClicked: root.view.use(row.at)
                }
            }
        }
    }
}
