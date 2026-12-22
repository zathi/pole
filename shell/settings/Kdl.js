.pragma library

// The part of KDL niri's config uses, read into nodes and written back as KDL or
// as home-manager's wayland.windowManager.niri.settings. A node is
// { name, args, props, children }.

function node(name, args, children, props) {
    return { name, args: args ?? [], props: props ?? {}, children: children ?? [] };
}

// niri tells 1.0 from 1, and JavaScript does not: a whole float is kept as { float }
function number(text) {
    const n = Number(text);
    return /[.eE]/.test(text) && Number.isInteger(n) ? { float: n } : n;
}
function plain(value) {
    return value?.float ?? value;
}
function figure(value) {
    return value !== null && typeof value === "object" ? value.float.toFixed(1) : String(value);
}

function parse(text) {
    let at = 0;
    const fail = why => { throw new Error(`${why} on line ${text.slice(0, at).split("\n").length}`); };
    const starts = what => text.startsWith(what, at);

    // spaces and comments; lines too when asked
    function skip(lines) {
        for (;;) {
            const c = text[at];
            if (c === "\\") {
                const end = /^\\[ \t]*(\/\/[^\n]*)?\r?\n/.exec(text.slice(at));
                if (!end)
                    return;
                at += end[0].length;
            } else if (c === " " || c === "\t" || c === "\r" || c === "\ufeff" || lines && (c === "\n" || c === ";"))
                at++;
            else if (starts("//")) {
                while (at < text.length && text[at] !== "\n")
                    at++;
            } else if (starts("/*")) {
                let deep = 0;
                do {
                    if (starts("/*")) { deep++; at += 2; }
                    else if (starts("*/")) { deep--; at += 2; }
                    else at++;
                } while (deep > 0 && at < text.length);
            } else
                return;
        }
    }
    function raw() {
        const open = /^r?(#*)"/.exec(text.slice(at, at + 32));
        const close = '"' + open[1];
        const from = at + open[0].length;
        const to = text.indexOf(close, from);
        if (to < 0)
            fail("a string does not end");
        at = to + close.length;
        return text.slice(from, to);
    }
    function quoted() {
        const known = { n: "\n", t: "\t", r: "\r", b: "\b", f: "\f", s: " " };
        let out = "";
        for (at++; text[at] !== '"'; at++) {
            if (at >= text.length)
                fail("a string does not end");
            if (text[at] !== "\\")
                out += text[at];
            else if (text[++at] === "u") {
                const code = /^u\{([0-9a-fA-F]+)\}/.exec(text.slice(at, at + 12));
                if (!code)
                    fail("a character is not written right");
                out += String.fromCodePoint(parseInt(code[1], 16));
                at += code[0].length - 1;
            } else
                out += known[text[at]] ?? text[at];
        }
        at++;
        return out;
    }
    function word() {
        const from = at;
        while (at < text.length && !/[\s{}()<>\[\]=,;"\\]/.test(text[at]) && !starts("//") && !starts("/*"))
            at++;
        if (at === from)
            fail(at < text.length ? `"${text[at]}" is out of place` : "it ends too soon");
        return text.slice(from, at);
    }
    const isRaw = () => /^(r#*|#+)"/.test(text.slice(at, at + 32));
    // [value, whether it can only be a value]
    function value() {
        if (text[at] === "(") // a type, which niri does not use
            at = text.indexOf(")", at) + 1;
        if (isRaw())
            return [raw(), false];
        if (text[at] === '"')
            return [quoted(), false];
        const w = word();
        const known = { "true": true, "false": false, "null": null, "#true": true, "#false": false, "#null": null };
        if (w in known)
            return [known[w], true];
        if (/^[+-]?\d[\d_]*(\.\d[\d_]*)?([eE][+-]?\d+)?$/.test(w))
            return [number(w.replace(/_/g, "")), true];
        return [w, false];
    }
    function nodes(inside) {
        const all = [];
        for (;;) {
            skip(true);
            if (at >= text.length) {
                if (inside)
                    fail("a { is not closed");
                return all;
            }
            if (text[at] === "}") {
                if (!inside)
                    fail("a } is out of place");
                at++;
                return all;
            }
            const off = starts("/-");
            if (off) {
                at += 2;
                skip(true);
            }
            const one = node(String(value()[0]));
            for (;;) {
                skip(false);
                if (at >= text.length || text[at] === "\n" || text[at] === ";" || text[at] === "}")
                    break;
                const drop = starts("/-");
                if (drop) {
                    at += 2;
                    skip(false);
                }
                if (text[at] === "{") {
                    at++;
                    const inner = nodes(true);
                    if (!drop)
                        one.children = inner;
                    continue;
                }
                const [first, fixed] = value();
                if (!fixed && text[at] === "=") {
                    at++;
                    const [second] = value();
                    if (!drop)
                        one.props[first] = second;
                } else if (!drop)
                    one.args.push(first);
            }
            if (!off)
                all.push(one);
        }
    }
    return nodes(false);
}

// the last one, which is the one niri keeps
function child(from, name) {
    return (from?.children ?? []).filter(n => n.name === name).pop() ?? null;
}
// value at a path of names: undefined when it is not written. A bare name is on.
function read(from, path) {
    const found = path.reduce((n, name) => child(n, name), from);
    return !found ? undefined : found.args.length > 0 ? plain(found.args[0]) : true;
}
// a copy with this child in the place of the ones with its name, or without them
function put(from, name, next) {
    const kept = [];
    let done = false;
    for (const n of from.children) {
        if (n.name !== name)
            kept.push(n);
        else if (next && !done) {
            kept.push(next);
            done = true;
        }
    }
    if (next && !done)
        kept.push(next);
    return node(from.name, from.args, kept, from.props);
}

function quote(text) {
    return '"' + text.replace(/\\/g, "\\\\").replace(/"/g, '\\"').replace(/\n/g, "\\n").replace(/\t/g, "\\t") + '"';
}

function kdl(nodes, indent) {
    const pad = indent ?? "";
    const bare = name => /^[A-Za-z_][\w+.-]*$/.test(name) && !/^(true|false|null)$/.test(name) ? name : quote(name);
    const say = v => typeof v === "string" ? quote(v) : figure(v);
    return nodes.map(n => pad + [bare(n.name), ...n.args.map(say),
        ...Object.keys(n.props).map(k => `${bare(k)}=${say(n.props[k])}`),
        ...(n.children.length > 0 ? [`{\n${kdl(n.children, pad + "    ")}\n${pad}}`] : [])].join(" ")).join("\n");
}

const reserved = ["if", "then", "else", "let", "in", "with", "rec", "inherit", "assert", "or"];

function nix(nodes, indent) {
    const pad = indent ?? "";
    const say = v => typeof v === "string" ? quote(v).replace(/\$\{/g, "\\${") : figure(v);
    const name = k => /^[A-Za-z_][\w'-]*$/.test(k) && !reserved.includes(k) ? k : say(k);
    const list = values => `[ ${values.map(v => plain(v) < 0 ? `(${figure(v)})` : say(v)).join(" ")} ]`;

    // what a node is, as [path, value]
    function pair(n, pad) {
        const more = pad + "  ";
        const props = Object.keys(n.props);
        if (props.length === 0 && n.children.length === 0)
            return [[], n.args.length === 0 ? "{ }" : n.args.length === 1 ? say(n.args[0]) : list(n.args)];
        const parts = [];
        if (n.args.length > 0)
            parts.push(pad => [["_args"], list(n.args)]);
        if (props.length === 1)
            parts.push(pad => [["_props", name(props[0])], say(n.props[props[0]])]);
        else if (props.length > 1)
            parts.push(pad => [["_props"], `{\n${props.map(p => `${pad}  ${name(p)} = ${say(n.props[p])};`).join("\n")}\n${pad}}`]);
        const names = n.children.map(c => c.name);
        if (new Set(names).size < names.length) // an attribute set has each name once
            parts.push(pad => [["_children"], `[\n${n.children.map(c => `${pad}  { ${one(c, pad + "  ")} }`).join("\n")}\n${pad}]`]);
        else
            n.children.forEach(c => parts.push(pad => {
                const [path, value] = pair(c, pad);
                return [[name(c.name), ...path], value];
            }));
        if (parts.length === 1)
            return parts[0](pad);
        return [[], `{\n${parts.map(part => {
            const [path, value] = part(more);
            return `${more}${path.join(".")} = ${value};`;
        }).join("\n")}\n${pad}}`];
    }
    function one(n, pad) {
        const [path, value] = pair(n, pad);
        return `${[name(n.name), ...path].join(".")} = ${value};`;
    }
    return nodes.map(n => pad + one(n, pad)).join("\n");
}
