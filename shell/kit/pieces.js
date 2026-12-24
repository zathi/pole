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

// The rows of a list, or its columns with "across": groups that a straight line parts.
function lines(list, across) {
    const from = across ? "x" : "y", side = across ? "width" : "height", found = [];
    let end = -Infinity;
    list.slice().sort((p, q) => p.shape[from] - q.shape[from]).forEach(p => {
        if (p.shape[from] > end - 1)
            found.push([p]);
        else
            found[found.length - 1].push(p);
        end = Math.max(end, p.shape[from] + p.shape[side]);
    });
    return found;
}

// One shape cut across in slices that touch, or down with "across" false, as large as their
// shares. The corners and edges of the cut are nobody's.
function cut(shape, shares, across) {
    if (shares.length === 1)
        return [shape];
    const side = across ? "width" : "height", from = across ? "x" : "y";
    const whole = shares.reduce((sum, n) => sum + Math.max(1, n), 0);
    let start = shape[from];
    return shares.map((share, n) => {
        const size = shape[side] * Math.max(1, share) / whole, first = n === 0, last = n === shares.length - 1;
        const corners = across ? [first, last, last, first] : [first, first, last, last];
        const edges = across ? [first, true, last, true] : [true, first, true, last];
        const slice = {
            x: shape.x, y: shape.y, width: shape.width, height: shape.height,
            round: shape.round.map((v, c) => corners[c] ? v : 0),
            outer: shape.outer.map((v, c) => corners[c] ? v : 0),
            inner: shape.inner.map((v, e) => edges[e] ? v : 0),
            joint: across ? [last ? shape.joint[0] : 1, shape.joint[1]] : [shape.joint[0], last ? shape.joint[1] : 1]
        };
        slice[from] = start;
        slice[side] = size;
        start += size;
        return slice;
    });
}

// Which of the more go with each of the fewer, both in order: neighbours stay neighbours, so
// nothing crosses. Each of the fewer has at least one, and together they travel the least.
function share(more, fewer) {
    const n = more.length, m = fewer.length, far = [], from = [];
    for (let i = 0; i < n; i++) {
        far.push([]);
        from.push([]);
        for (let j = 0; j < m; j++) {
            const stay = i > 0 ? far[i - 1][j] : j === 0 ? 0 : Infinity, step = i > 0 && j > 0 ? far[i - 1][j - 1] : Infinity;
            far[i].push(Math.abs(more[i] - fewer[j]) + Math.min(stay, step));
            from[i].push(step < stay);
        }
    }
    const mine = fewer.map(() => []);
    for (let i = n - 1, j = m - 1; i >= 0; i--) {
        mine[j].unshift(i);
        if (from[i][j])
            j--;
    }
    return mine;
}

// a whole group cut by the same lines: a list of parts for each share
function cutAll(list, shares, across) {
    if (shares.length === 1)
        return [list];
    const from = across ? "x" : "y", side = across ? "width" : "height", all = bounds(list.map(p => p.shape));
    const whole = shares.reduce((sum, n) => sum + n, 0), found = shares.map(() => []);
    for (const p of list) {
        let start = all[from];
        const most = shares.map(n => {
            const end = start + all[side] * n / whole;
            const inside = Math.min(end, p.shape[from] + p.shape[side]) - Math.max(start, p.shape[from]);
            start = end;
            return inside;
        });
        const kept = most.map((n, i) => i).filter(i => most[i] >= 1);
        const slices = cut(p.shape, kept.map(i => most[i]), across);
        kept.forEach((i, n) => found[i].push(Object.assign({}, p, { shape: slices[n] })));
    }
    // none of it was there: the nearest is only a line
    return found.map((of, i) => of.length ? of : [Object.assign({}, list[0], { shape: cut(Object.assign({}, list[0].shape, all), shares, across)[i] })]);
}

// One group becoming another: by rows, then by columns, and again inside each, cutting where
// the other side has more. add(part of now, part of next).
function meet(now, next, add) {
    if (now.length === 1 && next.length === 1) {
        add(now[0], next[0]);
        return;
    }
    let across = false, a = lines(now, across), b = lines(next, across);
    if (a.length === 1 && b.length === 1) {
        across = true;
        a = lines(now, across);
        b = lines(next, across);
    }
    const middles = list => list.map(of => middle(bounds(of.map(p => p.shape))));
    if (a.length === 1 && b.length === 1) { // they lie over each other, as when it was turned round
        const one = list => list.map(p => [p]).sort((p, q) => middle(p[0].shape).x - middle(q[0].shape).x);
        a = one(now);
        b = one(next);
    }
    const at = list => middles(list).map(m => across ? m.x : m.y), size = of => bounds(of.map(p => p.shape))[across ? "width" : "height"];
    const back = a.length < b.length, more = back ? b : a, fewer = back ? a : b;
    share(at(more), at(fewer)).forEach((mine, j) => {
        const slices = cutAll(fewer[j], mine.map(i => Math.max(1, size(more[i]))), across);
        mine.forEach((i, n) => back ? meet(slices[n], more[i], add) : meet(more[i], slices[n], add));
    });
}

// Slices of one tile that have met are that tile again, so that turning it round over and
// over does not cut it ever finer. "most" parts at the end: past that also those still apart.
function heal(now, most) {
    const keys = [...new Set(now.map(p => p.key))], tight = now.length <= most;
    return keys.map(key => now.filter(p => p.key === key)).reduce((all, of) => {
        const shapes = of.map(p => p.shape), whole = bounds(shapes);
        const filled = shapes.reduce((sum, r) => sum + r.width * r.height, 0) / Math.max(1, whole.width * whole.height);
        if (of.length === 1 || (tight && filled < 0.97))
            return all.concat(of);
        const ends = [[0, 0], [1, 0], [1, 1], [0, 1]].map(([right, below]) => shapes.reduce((best, r) => {
            const away = t => Math.hypot(t.x + right * t.width - whole.x - right * whole.width, t.y + below * t.height - whole.y - below * whole.height);
            return away(r) < away(best) ? r : best;
        }));
        return all.concat([{ key: of[0].key, shape: Object.assign(whole, {
            round: ends.map((r, i) => r.round[i]), outer: ends.map((r, i) => r.outer[i]),
            inner: [ends[0].inner[0], ends[0].inner[1], ends[2].inner[2], ends[2].inner[3]], joint: [0, 0]
        }) }]);
    }, []);
}

// drawn: [{ key, shape }] at this moment. next: tiles. group: what holds them. most: how
// many parts are too many. The result is the parts of next, each from where it is.
function plan(drawn, next, group, most) {
    const now = heal(drawn, most);
    const ends = next.map(t => ({ key: t.key, shape: rest(t, group) }));
    if (!now.length || !ends.length)
        return ends.map(e => ({ was: undefined, key: e.key, from: e.shape, to: e.shape }));
    const part = (a, b) => ({ was: a.key, key: b.key, from: a.shape, to: b.shape });
    // what is in both, like the field, is only itself
    const both = ends.filter(e => now.filter(p => p.key === e.key).length === 1), kept = p => both.some(e => e.key === p.key);
    const parts = both.map(e => part(now.find(p => p.key === e.key), e));
    const old = now.filter(p => !kept(p)), fresh = ends.filter(e => !kept(e));
    if (!old.length && !fresh.length)
        return parts;
    // with nothing on the other side they go behind the last that stays, or come from there
    const behind = side => {
        const last = parts[parts.length - 1][side], r = Math.min(last.width, last.height) / 2;
        return Object.assign({}, last, { x: last.x + r, y: last.y + r / 2, width: Math.max(1, last.width - 2 * r), height: r, joint: [0, 0], inner: [0, 0, 0, 0] });
    };
    meet(old.length ? old : [{ key: undefined, shape: behind("from") }], fresh.length ? fresh : [{ key: undefined, shape: behind("to") }],
        (p, q) => parts.push(part(p, q)));
    return parts;
}
