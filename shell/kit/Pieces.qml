import QtQuick
import qs
import "pieces.js" as Plan

// The grounds of a group of tiles while they move: they come out of a line, part from one
// piece into tiles, and turn into another group. Only grounds: what is on a tile keeps its
// size, is cut by room() and fades. At rest each tile draws its own, so show this while
// "moving" is true.
//
// Everything can be turned round at any moment and goes on from where it is.
Item {
    id: root

    // [{ key, x, y, width, height, under }], in the coordinates of this item. A new list
    // moves the tiles, or, with the group closed, is just there. A tile with "under" that
    // comes later slips out from behind the one above it.
    property var tiles: []
    property bool fixed: false // a new list is just there
    property real grown: 0 // from the line to the full size
    property real split: 0 // from one piece to tiles
    property real gap: Spec.pieceGap
    property real radius: Livery.radiusCard
    property var elevation: Spec.tileElevation
    readonly property bool moving: growing.running || splitting.running || moves.running || slips.running || fades.running

    signal closed()

    // open, or turn round on the way out
    function open(): void {
        const fresh = grown < Spec.pieceSeam / 10;
        if (fresh)
            anchor = middle(group);
        turn(1, 0, fresh ? Spec.lead : 0);
    }

    // back into the line, there or, from full size, towards the middle of a place
    function close(place = undefined, wait = 0): void {
        if (place !== undefined && grown === 1)
            anchor = middle(place);
        turn(0, wait + Spec.tail, wait);
    }

    // Where the tile is now, or the one it was before the last change. For cutting what is
    // on it.
    function room(key: string): rect {
        return cover(parts.filter(p => p.key === key));
    }
    function roomBefore(key: string): rect {
        return cover(parts.filter(p => p.was === key));
    }

    property point anchor
    property var parts: []
    property var group: ({ x: 0, y: 0, width: 0, height: 0 })
    property var groupBefore: group
    property real moved: 1
    property real slipped: 1
    property real faded: 0
    property int slots: Spec.pieceSlots // more only when more are needed, so that few are made on the way

    // the whole now, for how flat the line is
    readonly property real wide: groupBefore.width + (group.width - groupBefore.width) * moved
    readonly property real tall: groupBefore.height + (group.height - groupBefore.height) * moved
    readonly property real across: wide > 0 ? Math.min(1, Spec.pieceLine / wide) * (1 - grown) + grown : 1
    readonly property real along: tall > 0 ? Math.max(grown, Spec.pieceLineHeight / tall) : 1

    function middle(place: var): point {
        return Qt.point(place.x + place.width / 2, place.y + place.height / 2);
    }

    function turn(to: int, first: int, second: int): void {
        growing.stop();
        splitting.stop();
        growWait.duration = Motion.ms(first);
        splitWait.duration = Motion.ms(second);
        grow.to = to;
        part.to = to;
        growing.start();
        splitting.start();
    }

    // a part as it is now, before the group's scale
    function shape(p: var): var {
        const s = Plan.mix(p.from, p.to, moved);
        if (p.late) {
            const above = lowest(p.to);
            s.y = above === undefined ? s.y : (above - s.height) * (1 - slipped) + s.y * slipped;
        }
        return s;
    }

    // the bottom of what is over it
    function lowest(place: var): var {
        const over = parts.filter(p => !p.under && p.to.y < place.y).map(p => {
            const s = Plan.mix(p.from, p.to, moved);
            return s.y + s.height;
        });
        return over.length ? Math.max(...over) : undefined;
    }

    // a part as it is drawn: the inner edges reach for each other while it is one piece
    function drawn(p: var): var {
        const s = shape(p), joins = gap / 2 * (split < Spec.pieceNear ? 1 : 1 - split);
        const left = s.x - joins * s.inner[0], top = s.y - joins * s.inner[1];
        const right = s.x + s.width + joins * s.inner[2], bottom = s.y + s.height + joins * s.inner[3];
        // where two touch they overlap, by the same however small the group is
        const near = split < Spec.pieceNear, over = i => Spec.pieceSeam * Math.max(s.joint[i], near ? s.inner[i + 2] : 0);
        const x = anchor.x + (left - anchor.x) * across, y = anchor.y + (top - anchor.y) * along;
        const width = (right - left) * across + over(0), height = (bottom - top) * along + over(1);
        const most = Math.min(width, height) / 2;
        return {
            x, y, width, height,
            corners: s.round.map((r, i) => Math.min(most, radius * (s.outer[i] * (1 - split) + r * split)))
        };
    }

    // As they are drawn at this moment, and what the light of each falls on: the whole while
    // it is one piece, then its tile. Once a frame for all of them
    readonly property var places: moving ? parts.map(p => drawn(p)) : []
    readonly property var lights: {
        const at = places, of = parts;
        if (at.length !== of.length || !at.length)
            return [];
        const now = {}, was = {}, add = (map, key, i) => (map[key] = map[key] ?? []).push(at[i]);
        of.forEach((p, i) => {
            add(now, p.key, i);
            add(was, p.was, i);
        });
        for (const map of [now, was])
            for (const key in map)
                map[key] = Plan.bounds(map[key]);
        const all = Plan.bounds(at.filter((p, i) => !of[i].under));
        return of.map(p => {
            const to = p.key === undefined ? was[p.was] : now[p.key], from = p.was === undefined ? to : was[p.was];
            const mix = side => all[side] + (from[side] + (to[side] - from[side]) * moved - all[side]) * split;
            return { x: mix("x"), y: mix("y"), width: mix("width"), height: mix("height") };
        });
    }

    function cover(list: var): rect {
        if (!list.length)
            return Qt.rect(0, 0, 0, 0);
        const all = Plan.bounds(list.map(p => drawn(p)));
        return Qt.rect(all.x, all.y, all.width, all.height);
    }

    function same(a: var, b: var): bool {
        return a.length === b.length && a.every((t, i) => ["key", "x", "y", "width", "height", "under"].every(k => t[k] === b[i][k]));
    }

    property var last: []
    onTilesChanged: {
        const next = tiles ?? [];
        if (same(next, last))
            return;
        last = next;
        const there = fixed || grown === 0 && !growing.running;
        const whole = Plan.bounds(next), rest = t => Plan.rest(t, whole);
        const now = parts.filter(p => !p.under && !p.gone).map(p => ({ key: p.key, shape: shape(p) }));
        const unders = parts.filter(p => p.under && !p.gone);
        const plan = Plan.plan(there ? [] : now, next.filter(t => !t.under), whole, 2 * Spec.pieceSlots);
        let comes = false, goes = false, slides = false;
        for (const t of next.filter(t => t.under)) {
            const had = there ? undefined : unders.find(p => p.key === t.key);
            const late = !there && (!had || (had.late && slipped < 1));
            comes = comes || (late && !had);
            slides = slides || late;
            plan.push({
                was: had?.key, key: t.key, under: true, late,
                from: had ? (had.late ? Plan.mix(had.from, had.to, moved) : shape(had)) : rest(t), to: rest(t)
            });
        }
        if (!there) {
            for (const p of unders.filter(p => !next.some(t => t.under && t.key === p.key))) {
                goes = true;
                const s = shape(p);
                plan.push({ was: p.key, under: true, gone: true, from: s, to: s });
            }
        }
        moves.stop();
        fades.stop();
        if (comes || !slides)
            slips.stop();
        const before = { x: 0, y: 0, width: wide, height: tall };
        groupBefore = there ? whole : before;
        group = whole;
        moved = there ? 1 : 0;
        faded = 0;
        if (comes)
            slipped = 0;
        else if (!slides)
            slipped = 1;
        slots = Math.max(slots, plan.length);
        parts = plan;
        if (there) {
            anchor = middle(whole);
            return;
        }
        moves.start();
        if (comes)
            slips.start();
        if (goes)
            fades.start();
    }

    Morph { id: moves; target: root; property: "moved"; to: 1 }
    Morph { id: fades; target: root; property: "faded"; to: 1; duration: Motion.delay }
    SequentialAnimation {
        id: slips
        PauseAnimation { duration: Motion.ms(Spec.pieceSlip) }
        Morph { target: root; property: "slipped"; to: 1 }
    }
    SequentialAnimation {
        id: growing
        onFinished: if (root.grown === 0) root.closed()
        PauseAnimation { id: growWait }
        Morph { id: grow; target: root; property: "grown" }
    }
    SequentialAnimation {
        id: splitting
        PauseAnimation { id: splitWait }
        Morph { id: part; target: root; property: "split" }
    }

    // the shadows under every line, and the lines under every ground
    Item { id: shades; anchors.fill: parent }
    Item { id: lines; anchors.fill: parent }
    Item { id: grounds; anchors.fill: parent }

    Repeater {
        model: root.slots

        Item {
            id: piece

            required property int index
            readonly property var part: root.parts[index]
            readonly property bool shown: root.moving && part !== undefined && (!part.late || root.slipped > 0)
            readonly property var at: shown && root.places[index] || { x: 0, y: 0, width: 0, height: 0, corners: [0, 0, 0, 0] }
            readonly property var lit: shown && root.lights[index] || at
            readonly property real fade: part?.gone ? 1 - root.faded : 1

            Elevation {
                parent: shades
                x: piece.at.x
                y: piece.at.y
                width: piece.at.width
                height: piece.at.height
                radius: Math.max(...piece.at.corners)
                elevation: root.elevation.filter(l => l.blur > 0)
                visible: piece.shown
                // a line has none: whole, those of all the pieces would add up under it
                opacity: piece.fade * root.grown
            }
            Repeater {
                model: root.elevation.filter(l => l.blur === 0)

                Rectangle {
                    required property var modelData
                    readonly property real line: modelData.spread

                    parent: lines
                    x: piece.at.x - line
                    y: piece.at.y - line
                    width: piece.at.width + 2 * line
                    height: piece.at.height + 2 * line
                    topLeftRadius: piece.at.corners[0] + line
                    topRightRadius: piece.at.corners[1] + line
                    bottomRightRadius: piece.at.corners[2] + line
                    bottomLeftRadius: piece.at.corners[3] + line
                    color: "transparent"
                    border.width: line
                    border.color: modelData.color
                    visible: piece.shown
                    opacity: piece.fade
                }
            }
            Ground {
                parent: grounds
                z: piece.part?.under ? 0 : 1
                x: piece.at.x
                y: piece.at.y
                width: piece.at.width
                height: piece.at.height
                topLeftRadius: piece.at.corners[0]
                topRightRadius: piece.at.corners[1]
                bottomRightRadius: piece.at.corners[2]
                bottomLeftRadius: piece.at.corners[3]
                whole: Qt.rect(piece.lit.x - x, piece.lit.y - y, piece.lit.width, piece.lit.height)
                visible: piece.shown
                opacity: piece.fade
            }
        }
    }
}
