.pragma library

// Where screens may sit. A box is { x, y, w, h } in logical px. Screens touch along
// an edge and never overlap, or the pointer cannot cross and niri moves them itself.

function overlap(a, b) {
    return a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h;
}

// the nearest place for box against one of the others. Edges and middles pull it
// within magnet px; least is how much of an edge it keeps in common.
function snap(box, others, magnet, least) {
    const along = (at, size, from, length) => {
        const keep = Math.min(least, size, length);
        const to = Math.max(from - size + keep, Math.min(from + length - keep, at));
        const pull = [from, from + length - size, from + (length - size) / 2]
            .filter(p => Math.abs(p - to) <= magnet).sort((a, b) => Math.abs(a - to) - Math.abs(b - to))[0];
        return Math.round(pull ?? to);
    };
    const places = [];
    for (const o of others) {
        const y = along(box.y, box.h, o.y, o.h);
        const x = along(box.x, box.w, o.x, o.w);
        places.push({ x: o.x - box.w, y }, { x: o.x + o.w, y }, { x, y: o.y - box.h }, { x, y: o.y + o.h });
    }
    const far = p => (p.x - box.x) ** 2 + (p.y - box.y) ** 2;
    const free = places.filter(p => !others.some(o => overlap({ x: p.x, y: p.y, w: box.w, h: box.h }, o)));
    return free.sort((a, b) => far(a) - far(b))[0] ?? { x: box.x, y: box.y };
}

// every box against the ones before it, the nearest to the first one first, and
// the whole starting at 0, 0. A layout that already holds only moves to 0, 0.
function settle(first, rest, least) {
    const placed = [first];
    const far = b => (b.x + b.w / 2 - first.x - first.w / 2) ** 2 + (b.y + b.h / 2 - first.y - first.h / 2) ** 2;
    for (const box of rest.slice().sort((a, b) => far(a) - far(b)))
        placed.push(Object.assign({}, box, snap(box, placed, 0, least)));
    const x = Math.min(...placed.map(b => b.x));
    const y = Math.min(...placed.map(b => b.y));
    return placed.map(b => Object.assign({}, b, { x: b.x - x, y: b.y - y }));
}

// the edge a box shares with the others, as a thin box, or null
function shared(box, others) {
    for (const o of others) {
        const top = Math.max(box.y, o.y), bottom = Math.min(box.y + box.h, o.y + o.h);
        const left = Math.max(box.x, o.x), right = Math.min(box.x + box.w, o.x + o.w);
        if (bottom > top && (box.x === o.x + o.w || o.x === box.x + box.w))
            return { x: left, y: top, w: 0, h: bottom - top };
        if (right > left && (box.y === o.y + o.h || o.y === box.y + box.h))
            return { x: left, y: top, w: right - left, h: 0 };
    }
    return null;
}
