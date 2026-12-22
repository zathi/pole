.pragma library

// The calculator's sums. solve(text, ans) gives:
//   { value, unit }        the answer; whole is false while something is missing
//   { error, from, to }    plain words, and the part of the text that fails
// ghosts is how many closing brackets are still missing.

const constants = { "π": Math.PI, pi: Math.PI, e: Math.E };
const functions = {
    "√": Math.sqrt, sqrt: Math.sqrt, abs: Math.abs, round: Math.round, floor: Math.floor, ceil: Math.ceil,
    sin: Math.sin, cos: Math.cos, tan: Math.tan, log: Math.log10, ln: Math.log
};

// each kind of unit, by how much of its base one is
const units = [
    { mm: 0.001, cm: 0.01, m: 1, km: 1000, in: 0.0254, inch: 0.0254, inches: 0.0254, ft: 0.3048, feet: 0.3048, yd: 0.9144, mi: 1609.344, miles: 1609.344, nmi: 1852 },
    { mg: 0.001, g: 1, kg: 1000, t: 1e6, oz: 28.349523125, lb: 453.59237, lbs: 453.59237 },
    { ml: 0.001, cl: 0.01, l: 1, m3: 1000, "m³": 1000, tsp: 0.00492892159375, tbsp: 0.01478676478125, floz: 0.0295735295625, cup: 0.2365882365, pt: 0.473176473, gal: 3.785411784 },
    { cm2: 0.0001, "cm²": 0.0001, m2: 1, "m²": 1, ha: 10000, km2: 1e6, "km²": 1e6, ft2: 0.09290304, "ft²": 0.09290304, acre: 4046.8564224, acres: 4046.8564224 },
    { "m/s": 1, "km/h": 1 / 3.6, kmh: 1 / 3.6, mph: 0.44704, kn: 1852 / 3600 },
    { ms: 0.001, s: 1, sec: 1, min: 60, h: 3600, hours: 3600, d: 86400, day: 86400, days: 86400, wk: 604800, weeks: 604800 },
    { b: 1, kb: 1e3, mb: 1e6, gb: 1e9, tb: 1e12, kib: 1024, mib: 1048576, gib: 1073741824, tib: 1099511627776 },
    { deg: Math.PI / 180, "°": Math.PI / 180, rad: 1 }
];
const heat = {
    c: [v => v + 273.15, v => v - 273.15], "°c": [v => v + 273.15, v => v - 273.15],
    f: [v => (v + 459.67) / 1.8, v => v * 1.8 - 459.67], "°f": [v => (v + 459.67) / 1.8, v => v * 1.8 - 459.67],
    k: [v => v, v => v]
};

function known(unit) {
    return unit in heat || units.some(kind => unit in kind);
}
function convert(value, from, to) {
    if (from === to)
        return value;
    if (from in heat && to in heat)
        return heat[to][1](heat[from][0](value));
    const kind = units.find(k => from in k && to in k);
    return kind ? value * kind[from] / kind[to] : null;
}

function fail(error, from, to) {
    throw { error, from, to };
}

function read(text) {
    const tokens = [];
    const shape = /\s+|(\d{1,3}(?: \d{3})+(?:[.,]\d+)?|\d+(?:[.,]\d+)*|[.,]\d+)|([+\-−*×/÷^%()√]|°(?![cf]))|(°[cf]|km\/h|m\/s|[a-zµ]+[²³]|(?:km|cm|ft)2|m[23]|[a-zµπ]+)|(.)/gi;
    for (let m; (m = shape.exec(text));) {
        const at = { from: m.index, to: m.index + m[0].length };
        if (m[1] !== undefined) {
            let digits = m[1].replace(/ /g, "");
            const marks = digits.match(/[.,]/g) || [];
            // one mark is the decimal one, either of them; with several, only the last kind is
            if (marks.length > 1) {
                const last = marks[marks.length - 1];
                if (marks.filter(k => k === last).length > 1 && marks.some(k => k !== last))
                    fail("that number doesn't read right", at.from, at.to);
                digits = marks.every(k => k === last) ? digits.split(last).join("")
                    : digits.split(last === "." ? "," : ".").join("");
            }
            tokens.push(Object.assign(at, { number: Number(digits.replace(",", ".")) }));
        } else if (m[2] !== undefined) {
            const sign = { "−": "-", "*": "×", "/": "÷" }[m[2]] || m[2];
            tokens.push(Object.assign(at, sign === "√" ? { word: sign } : sign === "°" ? { word: "deg" } : { sign }));
        } else if (m[3] !== undefined) {
            tokens.push(Object.assign(at, { word: m[3].toLowerCase() }));
        } else if (m[4] !== undefined) {
            fail(`“${m[4]}” isn't part of a sum`, at.from, at.to);
        }
    }
    return tokens;
}

// the sum itself, by the usual order of things
function sum(text, ans) {
    const tokens = read(text);
    let i = 0, whole = true, ghosts = 0;
    const next = sign => tokens[i] && tokens[i].sign === sign;
    const ended = () => i >= tokens.length;

    const isUnit = t => t.word !== undefined && known(t.word) && !(t.word in constants);
    const name = t => text.slice(t.from, t.to);
    // the right side in the unit of the left one
    function match(left, right) {
        if (!left.unit && !right.unit)
            return;
        const bare = !left.unit ? left : !right.unit ? right : null;
        if (bare)
            fail("this needs a unit too", bare.from, bare.to);
        const from = right.unit.toLowerCase(), to = left.unit.toLowerCase();
        if (from !== to && from in heat)
            fail("temperatures need the same unit", right.from, right.to);
        const value = convert(right.value, from, to);
        if (value === null)
            fail(`${right.unit} and ${left.unit} don't mix`, right.from, right.to);
        right.value = value;
    }

    function plus() {
        let left = times();
        while (next("+") || next("-")) {
            const down = tokens[i++].sign === "-";
            if (ended()) {
                whole = false;
                break;
            }
            const right = times();
            if (right.percent)
                right.unit = left.unit;
            else
                match(left, right);
            // 200 + 10% is a tenth more
            const by = right.percent ? left.value * right.value : right.value;
            left = { value: down ? left.value - by : left.value + by, unit: left.unit, from: left.from, to: right.to };
        }
        return left;
    }
    function times() {
        let left = minus();
        while (!ended()) {
            const over = next("÷");
            const joined = !next("×") && !over && (next("(") || tokens[i].word !== undefined || tokens[i].number !== undefined);
            if (!next("×") && !over && !joined)
                break;
            if (!joined)
                i++;
            if (ended()) {
                whole = false;
                break;
            }
            const right = minus();
            // 1 h 30 min
            if (joined && left.unit && right.unit) {
                match(left, right);
                left = { value: left.value + right.value, unit: left.unit, from: left.from, to: right.to };
                continue;
            }
            if (right.unit && !over && left.unit)
                fail("two units can't be multiplied", left.from, right.to);
            if (over && right.unit) {
                if (!left.unit)
                    fail("can't divide by a unit", right.from, right.to);
                match(left, right);
            }
            if (over && right.value === 0)
                fail("can't divide by zero", right.from, right.to);
            left = { value: over ? left.value / right.value : left.value * right.value,
                unit: over && right.unit ? undefined : left.unit || right.unit, from: left.from, to: right.to };
        }
        return left;
    }
    function minus() {
        if (!next("-") && !next("+"))
            return power();
        const sign = tokens[i++];
        if (ended()) {
            whole = false;
            return { value: 0, from: sign.from, to: sign.to };
        }
        const inner = minus();
        return { value: sign.sign === "-" ? -inner.value : inner.value, percent: inner.percent, unit: inner.unit, from: sign.from, to: inner.to };
    }
    function power() {
        const base = after();
        if (!next("^"))
            return base;
        i++;
        if (ended()) {
            whole = false;
            return base;
        }
        const up = minus();
        if (base.unit || up.unit)
            fail("a unit can't have a power", base.from, up.to);
        const value = Math.pow(base.value, up.value);
        if (isNaN(value))
            fail("that power has no real answer", base.from, up.to);
        return { value, from: base.from, to: up.to };
    }
    function after() {
        let at = one();
        for (; !ended(); i++) {
            if (next("%"))
                at = { value: at.value / 100, percent: true, from: at.from, to: tokens[i].to };
            else if (tokens[i].word === "deg")
                at = { value: at.value * Math.PI / 180, from: at.from, to: tokens[i].to };
            else if (isUnit(tokens[i]) && !at.unit && !at.percent)
                at = { value: at.value, unit: name(tokens[i]), from: at.from, to: tokens[i].to };
            else
                break;
        }
        return at;
    }
    function one() {
        const t = tokens[i++];
        if (t.number !== undefined)
            return { value: t.number, from: t.from, to: t.to };
        if (t.word !== undefined) {
            if (t.word === "ans") {
                if (ans === null)
                    fail("there is no last answer yet", t.from, t.to);
                return { value: ans, from: t.from, to: t.to };
            }
            if (t.word in constants)
                return { value: constants[t.word], from: t.from, to: t.to };
            if (!(t.word in functions)) {
                // half of a name is not a mistake yet
                if (ended() && Object.keys(functions).concat("ans", "pi", "in", "to", "para").some(n => n.startsWith(t.word))) {
                    whole = false;
                    return { value: 1, from: t.from, to: t.to };
                }
                // km in mi: one of it
                if (isUnit(t))
                    return { value: 1, unit: name(t), from: t.from, to: t.to };
                fail(`don't know “${text.slice(t.from, t.to)}”`, t.from, t.to);
            }
            if (ended()) {
                whole = false;
                return { value: 0, from: t.from, to: t.to };
            }
            const inner = after();
            const keeps = ["abs", "round", "floor", "ceil"].includes(t.word);
            if (inner.unit && !keeps)
                fail(`${t.word} takes no unit`, inner.from, inner.to);
            const value = functions[t.word](inner.value);
            if (t.word === "√" || t.word === "sqrt" ? inner.value < 0 : isNaN(value))
                fail(t.word === "√" || t.word === "sqrt" ? "a negative number has no real root" : `${t.word} has no answer there`, inner.from, inner.to);
            if (!isFinite(value))
                fail(`${t.word} has no answer there`, inner.from, inner.to);
            return { value, unit: inner.unit, from: t.from, to: inner.to };
        }
        if (t.sign === "(") {
            if (ended()) {
                whole = false;
                ghosts++;
                return { value: 0, from: t.from, to: t.to };
            }
            const inner = plus();
            if (next(")"))
                return { value: inner.value, unit: inner.unit, from: t.from, to: tokens[i++].to };
            if (!ended())
                fail("something is missing here", tokens[i].from, tokens[i].to);
            ghosts++;
            whole = false;
            return { value: inner.value, unit: inner.unit, from: t.from, to: inner.to };
        }
        fail(t.sign === ")" ? "nothing opens this bracket" : "something is missing here", t.from, t.to);
    }

    const at = plus();
    if (!ended())
        fail(next(")") ? "nothing opens this bracket" : "something is missing here", tokens[i].from, tokens[i].to);
    if (!isFinite(at.value))
        fail("that is too big to write", at.from, at.to);
    // 18 km alone says nothing yet
    return { value: at.value, unit: at.unit, whole: whole && !(at.unit && tokens.length === 2), ghosts };
}

function solve(text, ans) {
    if (text.trim() === "")
        return { empty: true, ghosts: 0 };
    try {
        // 10 km in mi, or 5 in: an inch alone is no question
        const asked = /^(.*?)\s+(?:in|to|em|para)(?:\s+([a-zµ°]\S*)?)?\s*$/i.exec(text);
        const angle = asked && /^(.*[\d.)])\s*(deg|°|rad)$/i.exec(asked[1]);
        const amount = angle ? Object.assign(sum(angle[1], ans), { unit: angle[2] }) : asked ? sum(asked[1], ans) : null;
        if (amount && amount.unit) {
            const from = amount.unit, to = (asked[2] || "").toLowerCase();
            const start = text.lastIndexOf(asked[2] || "");
            if (!known(to)) {
                const half = to === "" || Object.keys(heat).concat(...units.map(Object.keys)).some(n => n.startsWith(to));
                if (!half)
                    fail(`don't know “${asked[2]}”`, start, start + to.length);
                return { value: amount.value, unit: from, whole: false, ghosts: 0 };
            }
            const value = convert(amount.value, from.toLowerCase(), to);
            if (value === null)
                fail(`${from} can't become ${asked[2]}`, start, start + to.length);
            return { value, unit: asked[2], whole: true, ghosts: 0 };
        }
        return sum(text, ans);
    } catch (e) {
        if (e.error === undefined)
            throw e;
        return { error: e.error, from: e.from, to: e.to, ghosts: 0 };
    }
}

// up to 10 digits, thousands spaced, and powers of ten when it gets very large or small
function write(value) {
    const size = Math.abs(value);
    if (size !== 0 && (size >= 1e15 || size < 1e-6)) {
        const parts = value.toExponential(9).split("e");
        return `${Number(parts[0])} × 10^${Number(parts[1])}`.replace(/-/g, "−");
    }
    // whole numbers are written whole
    const short = Number.isInteger(value) ? value : Number(value.toPrecision(10));
    const parts = Math.abs(short).toFixed(Number.isInteger(short) ? 0 : 15).split(".");
    const decimals = parts[1] ? shortDecimals(short) : "";
    return (short < 0 ? "−" : "") + parts[0].replace(/\B(?=(\d{3})+$)/g, " ") + (decimals ? "." + decimals : "");
}
function shortDecimals(value) {
    const text = Math.abs(value).toString();
    if (!text.includes("e"))
        return text.split(".")[1] || "";
    const parts = text.split("e-");
    return "0".repeat(Number(parts[1]) - 1) + parts[0].replace(".", "");
}
// what goes to the clipboard: digits another program can read
function bare(value) {
    return String(Number.isInteger(value) ? value : Number(value.toPrecision(10)));
}

// × ÷ − √ as they are typed; the caret keeps its place
function pretty(text, cursor) {
    const swap = s => s.replace(/\*/g, "×").replace(/\//g, (m, at, all) => /(^|[^a-z])k?m$/i.test(all.slice(0, at)) ? "/" : "÷")
        .replace(/-/g, "−").replace(/sqrt/gi, "√");
    return { text: swap(text), cursor: swap(text.slice(0, cursor)).length };
}

// the brackets around the caret: [open, close], close -1 when it is a ghost; or null
function pair(text, cursor) {
    let depth = 0, open = -1;
    for (let i = cursor - 1; i >= 0; i--) {
        if (text[i] === ")" && i !== cursor - 1)
            depth++;
        else if (text[i] === "(" && depth-- === 0) {
            open = i;
            break;
        }
    }
    if (open < 0)
        return null;
    depth = 0;
    for (let i = open; i < text.length; i++) {
        if (text[i] === "(")
            depth++;
        else if (text[i] === ")" && --depth === 0)
            return [open, i];
    }
    return [open, -1];
}
