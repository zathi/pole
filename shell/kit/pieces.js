.pragma library

// How one list of tiles becomes another. A tile is { key, x, y, width, height, under }.
// A part is what is drawn: a tile, or a slice of one while two lists have different counts.
// Its corners and edges go top left, top right, bottom right, bottom left and left, top,
// right, bottom. "outer" and "inner" say where it is in the group, "joint" which of its
// right and bottom edges touch another slice of the same tile.

const near = (a, b) => Math.abs(a - b) < 1;

function bounds(list) {
    if (!list.length)
        return { x: 0, y: 0, width: 0, height: 0 };
    const x = Math.min(...list.map(t => t.x)), y = Math.min(...list.map(t => t.y));
    return {
        x, y,
        width: Math.max(...list.map(t => t.x + t.width)) - x,
        height: Math.max(...list.map(t => t.y + t.height)) - y
    };
}

// a tile at rest, inside its group
function rest(tile, group) {
    const l = near(tile.x, group.x), t = near(tile.y, group.y);
    const r = near(tile.x + tile.width, group.x + group.width), b = near(tile.y + tile.height, group.y + group.height);
    return {
        x: tile.x, y: tile.y, width: tile.width, height: tile.height,
        round: [1, 1, 1, 1],
        outer: [l && t, r && t, r && b, l && b].map(Number),
        inner: [l, t, r, b].map(at => at ? 0 : 1),
        joint: [0, 0]
    };
}

function mix(a, b, t) {
    const n = (p, q) => p + (q - p) * t, all = (p, q) => p.map((v, i) => n(v, q[i]));
    return {
        x: n(a.x, b.x), y: n(a.y, b.y), width: n(a.width, b.width), height: n(a.height, b.height),
        round: all(a.round, b.round), outer: all(a.outer, b.outer), inner: all(a.inner, b.inner), joint: all(a.joint, b.joint)
    };
}

const middle = r => ({ x: r.x + r.width / 2, y: r.y + r.height / 2 });

// how far apart two are, less what they share
function far(a, b) {
    const p = middle(a), q = middle(b);
    const w = Math.min(a.x + a.width, b.x + b.width) - Math.max(a.x, b.x), h = Math.min(a.y + a.height, b.y + b.height) - Math.max(a.y, b.y);
    return Math.hypot(p.x - q.x, p.y - q.y) - (w > 0 && h > 0 ? Math.sqrt(w * h) : 0);
}

// which of them stand in the same row, from the top
function rows(list) {
    const found = [];
    list.map((r, i) => i).sort((a, b) => middle(list[a]).y - middle(list[b]).y).forEach(i => {
        const row = found[found.length - 1], y = middle(list[i]).y;
        if (row && y < row.end)
            row.of.push(i);
        else
            found.push({ of: [i], end: list[i].y + list[i].height });
    });
    return found.map(r => r.of);
}

// one shape cut in slices that touch, in the rows of the ones it meets, each as large as
// its share of them
function slice(shape, others) {
    const lines = rows(others);
    if (lines.length === 1)
        return cut(shape, others, true);
    const slices = [];
    cut(shape, lines.map(line => bounds(line.map(i => others[i]))), false).forEach((row, n) => {
        cut(row, lines[n].map(i => others[i]), true).forEach((s, i) => slices[lines[n][i]] = s);
    });
    return slices;
}

function cut(shape, others, across) {
    if (others.length === 1)
        return [shape];
    const at = others.map(middle), side = across ? "width" : "height", from = across ? "x" : "y";
    const order = others.map((o, i) => i).sort((a, b) => at[a][from] - at[b][from]);
    const whole = others.reduce((sum, o) => sum + Math.max(1, o[side]), 0), slices = [];
    let start = shape[from];
    order.forEach((i, n) => {
        const size = shape[side] * Math.max(1, others[i][side]) / whole, first = n === 0, last = n === order.length - 1;
        // which corners and edges are the shape's own
        const corners = across ? [first, last, last, first] : [first, first, last, last];
        const edges = across ? [first, true, last, true] : [true, first, true, last];
        slices[i] = {
            x: shape.x, y: shape.y, width: shape.width, height: shape.height,
            round: shape.round.map((v, c) => corners[c] ? v : 0),
            outer: shape.outer.map((v, c) => corners[c] ? v : 0),
            inner: shape.inner.map((v, e) => edges[e] ? v : 0),
            joint: across ? [last ? shape.joint[0] : 1, shape.joint[1]] : [shape.joint[0], last ? shape.joint[1] : 1]
        };
        slices[i][from] = start;
        slices[i][side] = size;
        start += size;
    });
    return slices;
}

// which of the many goes with each of the few: every one of the few gets one, then the
// others go to the nearest
function share(many, few) {
    const mine = few.map(() => []), free = new Set(many.map((m, i) => i)), open = new Set(few.map((f, i) => i));
    const pairs = [];
    many.forEach((m, i) => few.forEach((f, j) => pairs.push([m.key !== undefined && m.key === f.key ? -Infinity : far(m.shape, f.shape), i, j])));
    pairs.sort((a, b) => a[0] === b[0] ? 0 : a[0] - b[0]);
    for (const [, i, j] of pairs) {
        if (free.has(i) && open.has(j)) {
            mine[j].push(i);
            free.delete(i);
            open.delete(j);
        }
    }
    for (const [, i, j] of pairs) {
        if (free.has(i)) {
            mine[j].push(i);
            free.delete(i);
        }
    }
    return mine;
}

// now: [{ key, shape }] as drawn at this moment. next: tiles. The result has no more parts
// than the longer of the two, each from where it is. "group" is what holds them.
function plan(now, next, group) {
    const ends = next.map(t => ({ key: t.key, shape: rest(t, group) }));
    if (!now.length || !ends.length)
        return ends.map(e => ({ was: undefined, key: e.key, from: e.shape, to: e.shape }));
    const parts = [];
    if (now.length >= ends.length) {
        share(now, ends).forEach((mine, j) => {
            const to = slice(ends[j].shape, mine.map(i => now[i].shape));
            mine.forEach((i, n) => parts.push({ was: now[i].key, key: ends[j].key, from: now[i].shape, to: to[n] }));
        });
    } else {
        share(ends, now).forEach((mine, j) => {
            const from = slice(now[j].shape, mine.map(i => ends[i].shape));
            mine.forEach((i, n) => parts.push({ was: now[j].key, key: ends[i].key, from: from[n], to: ends[i].shape }));
        });
    }
    return parts;
}
