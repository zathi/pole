pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.settings
import "Kdl.js" as Kdl
import "Screens.js" as Screens

// niri's config, read and never written, and what was chosen here in its place.
// The choices do nothing until the person copies the lines they make.
Singleton {
    id: root

    readonly property string path: Quickshell.env("NIRI_CONFIG") || Quickshell.env("HOME") + "/.config/niri/config.kdl"
    readonly property string shortPath: path.replace(Quickshell.env("HOME") + "/", "~/")
    property var nodes: []
    property string why: "" // why it could not be read
    property bool nix: true // the lines are for home-manager, or for config.kdl

    property var outputs: [] // as niri sends them
    property string outputsWhy: ""
    property bool touchpad: false

    // the choices: { name: { mode, rate, scale, transform, vrr, x, y } },
    // { "mouse/accel-speed": value } and { "launcher toggle": "Mod+Space" }
    property var displays: ({})
    property var input: ({})
    property var binds: ({})
    property list<string> hidden // app ids to keep out of what others see

    function refresh(): void {
        why = "";
        try {
            nodes = load(path, 0);
        } catch (error) {
            nodes = [];
            why = error.message;
        }
        devices.reload();
        ask.running = true;
    }
    // with what it includes in its place
    function load(file: string, depth: int): var {
        const view = reader.createObject(root, { path: file });
        const text = view.text();
        const found = view.loaded;
        view.destroy();
        if (!found && depth === 0)
            throw new Error("there is no file at " + shortPath);
        const folder = file.slice(0, file.lastIndexOf("/") + 1);
        return Kdl.parse(text).reduce((all, n) => {
            if (n.name !== "include" || depth > Spec.includes)
                return all.concat([n]);
            const next = String(n.args[0]).replace(/^~(?=\/)/, Quickshell.env("HOME"));
            return all.concat(load(next.startsWith("/") ? next : folder + next, depth + 1));
        }, []);
    }

    Component {
        id: reader
        FileView {
            blockLoading: true
            printErrors: false
        }
    }
    FileView {
        id: devices
        path: "/proc/bus/input/devices"
        printErrors: false
        // PROP 5 is a pointer that is one big button; bcm5974 is Apple's
        onLoaded: root.touchpad = /touchpad|trackpad|bcm5974|PROP=5$/im.test(text())
    }
    Process {
        id: ask
        command: ["niri", "msg", "-j", "outputs"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.outputs = Object.values(JSON.parse(text)).sort((a, b) => a.name.localeCompare(b.name));
                    root.outputsWhy = "";
                } catch (error) {
                    root.outputs = [];
                    root.outputsWhy = Niri.why || "niri did not say which screens there are";
                }
            }
        }
    }

    // --- displays

    // the block of a screen, by its connector or by its make, model and serial
    function block(output: var): var {
        const names = [output.name, [output.make, output.model, output.serial ?? "Unknown"].join(" ")].map(n => n.toLowerCase());
        return nodes.find(n => n.name === "output" && names.includes(String(n.args[0]).toLowerCase())) ?? null;
    }
    // Flipped90 is flipped-90 in the config
    function turned(name: string): string {
        return name.replace(/^_/, "").toLowerCase().replace(/^flipped(?=\d)/, "flipped-");
    }

    // the screens that are on, as they are
    readonly property var kept: outputs.filter(o => o.logical && o.modes[o.current_mode]).map(o => {
        const mode = o.modes[o.current_mode];
        const vrr = Kdl.child(block(o), "variable-refresh-rate");
        return {
            name: o.name,
            label: o.model && o.model !== "Unknown" ? `${o.name} · ${o.model}` : o.name,
            modes: o.modes,
            vrrReady: o.vrr_supported,
            mode: `${mode.width}x${mode.height}`,
            rate: mode.refresh_rate,
            scale: o.logical.scale,
            transform: turned(o.logical.transform),
            vrr: vrr ? (vrr.props["on-demand"] ? "on demand" : "on") : o.vrr_enabled ? "on" : "off",
            x: o.logical.x,
            y: o.logical.y
        };
    })
    readonly property var screens: kept.map(s => sized(Object.assign({}, s, displays[s.name] ?? {})))
    readonly property var off: outputs.filter(o => !o.logical)

    function sized(screen: var): var {
        const [w, h] = screen.mode.split("x").map(n => Math.round(Number(n) / screen.scale));
        const side = /90|270/.test(screen.transform);
        return Object.assign(screen, { w: side ? h : w, h: side ? w : h });
    }
    readonly property var facts: ["mode", "rate", "scale", "transform", "vrr", "x", "y"]
    function differs(name: string, fact: string): bool {
        const [now, was] = [screens, kept].map(all => all.find(s => s.name === name));
        return now[fact] !== was[fact];
    }

    // only what differs from now is kept as a choice
    function choose(next: var): void {
        displays = next.reduce((all, s) => {
            const was = kept.find(k => k.name === s.name);
            const changed = facts.filter(f => s[f] !== was[f]);
            if (changed.length > 0)
                all[s.name] = changed.reduce((one, f) => Object.assign(one, { [f]: s[f] }), {});
            return all;
        }, {});
    }
    // a screen that changes size keeps its corner, and the others move to touch it
    function setScreen(name: string, change: var): void {
        const next = sized(Object.assign({}, screens.find(s => s.name === name), change));
        const rest = screens.filter(s => s.name !== name);
        const was = screens.find(s => s.name === name);
        choose(next.w === was.w && next.h === was.h ? [next, ...rest] : Screens.settle(next, rest, Spec.shareLeast));
    }
    function moveScreen(name: string, x: int, y: int): void {
        const moved = Object.assign({}, screens.find(s => s.name === name), { x, y });
        choose(Screens.settle(moved, screens.filter(s => s.name !== name), Spec.shareLeast));
    }

    readonly property var displayLines: screens.filter(s => displays[s.name]).map(s => {
        const output = outputs.find(o => o.name === s.name);
        const put = (n, name, args, props) => Kdl.put(n, name, Kdl.node(name, args, [], props));
        let n = block(output) ?? Kdl.node("output", [s.name]);
        // what did not change stays as it was written
        if (differs(s.name, "mode") || differs(s.name, "rate") || !Kdl.child(n, "mode"))
            n = put(n, "mode", [`${s.mode}@${(s.rate / 1000).toFixed(3)}`]);
        if (differs(s.name, "scale") || !Kdl.child(n, "scale"))
            n = put(n, "scale", [s.scale]);
        n = put(n, "transform", [s.transform]);
        n = put(n, "position", [], { x: s.x, y: s.y });
        if (differs(s.name, "vrr"))
            n = s.vrr === "off" ? Kdl.put(n, "variable-refresh-rate", null)
                : put(n, "variable-refresh-rate", [], s.vrr === "on" ? {} : { "on-demand": true });
        return n;
    })

    // --- keyboard, mouse and touchpad

    // what the config says at "mouse/accel-speed", or undefined
    function written(name: string): var {
        return nodes.filter(n => n.name === "input").map(n => Kdl.read(n, name.split("/"))).filter(v => v !== undefined).pop();
    }
    function inputValue(name: string, usual: var): var {
        return input[name] ?? written(name) ?? usual;
    }
    function setInput(name: string, value: var, usual: var): void {
        const next = Object.assign({}, input);
        delete next[name];
        if (value !== (written(name) ?? usual))
            next[name] = value;
        input = next;
    }
    readonly property var inputLines: {
        const names = Object.keys(input);
        if (names.length === 0)
            return [];
        // niri takes the keyboard's layout and options together
        const xkb = nodes.filter(n => n.name === "input").map(n => Kdl.child(Kdl.child(n, "keyboard"), "xkb")).filter(n => n).pop();
        let all = Kdl.node("input");
        for (const name of names) {
            const [device, ...path] = name.split("/");
            let place = Kdl.child(all, device) ?? Kdl.node(device);
            if (path[0] === "xkb") {
                const set = Kdl.child(place, "xkb") ?? xkb ?? Kdl.node("xkb");
                place = Kdl.put(place, "xkb", Kdl.put(set, path[1], input[name] === "" ? null : Kdl.node(path[1], [input[name]])));
            } else
                // a bare name is on
                place = Kdl.put(place, path[0], Kdl.node(path[0], input[name] === true ? [] : [input[name]]));
            all = Kdl.put(all, device, place);
        }
        return [all];
    }

    // --- windows

    property var windows: ({}) // the choices: gaps, corner, ring, width, follows
    readonly property var layoutNode: nodes.filter(n => n.name === "layout").pop() ?? null
    readonly property var ringNode: Kdl.child(layoutNode, "focus-ring")
    // the last rule for every window that says something of its corners
    readonly property var cornerNode: nodes.filter(n => n.name === "window-rule" && Kdl.child(n, "geometry-corner-radius")
        && !n.children.some(c => c.name === "match" || c.name === "exclude")).pop() ?? null
    readonly property color ringColor: {
        const said = Kdl.read(ringNode, ["active-color"]);
        return typeof said === "string" && /^#[0-9a-fA-F]{6}$/.test(said) ? said : Spec.niriRingColor;
    }
    readonly property var windowWas: ({
        gaps: Number(Kdl.read(layoutNode, ["gaps"]) ?? Spec.niriGaps),
        corner: Math.round(Number(Kdl.read(cornerNode, ["geometry-corner-radius"]) ?? 0)),
        ring: !Kdl.child(ringNode, "off"),
        width: Number(Kdl.read(ringNode, ["width"]) ?? Spec.niriRing),
        follows: written("focus-follows-mouse") !== undefined
    })
    function windowValue(name: string): var {
        return windows[name] ?? windowWas[name];
    }
    function dropWindow(name: string): void {
        const next = Object.assign({}, windows);
        delete next[name];
        windows = next;
    }
    function setWindow(name: string, value: var): void {
        if (value === windowWas[name])
            return dropWindow(name);
        windows = Object.assign({}, windows, { [name]: value });
    }
    readonly property var windowLines: {
        const all = [];
        let layout = Kdl.node("layout");
        if ("gaps" in windows)
            layout = Kdl.put(layout, "gaps", Kdl.node("gaps", [windows.gaps]));
        if ("ring" in windows || "width" in windows) {
            let ring = Kdl.put(ringNode ?? Kdl.node("focus-ring"), "width", Kdl.node("width", [windowValue("width")]));
            ring = Kdl.put(ring, "on", null);
            layout = Kdl.put(layout, "focus-ring", Kdl.put(ring, "off", windowValue("ring") ? null : Kdl.node("off")));
        }
        if (layout.children.length > 0)
            all.push(layout);
        // off is without the line; the row says so
        if (windows.follows)
            all.push(Kdl.node("input", [], [Kdl.node("focus-follows-mouse")]));
        return all;
    }
    readonly property var cornerLines: !("corner" in windows) ? [] : [Kdl.node("window-rule", [], [
        Kdl.node("geometry-corner-radius", [windows.corner]), Kdl.node("clip-to-geometry", [true])])]

    // --- binds

    readonly property var bound: nodes.filter(n => n.name === "binds").reduce((all, n) => all.concat(n.children), [])
    // actions, each with the key it gets, as a binds block
    function bindsOf(actions: var): var {
        const made = actions.map(a => {
            const old = Binds.of(a.id);
            const props = old ? old.props : a.locked ? { "allow-when-locked": true } : {};
            return Kdl.node(a.key, [], [Kdl.node("spawn", ["pole", "call", ...a.args])], props);
        });
        return made.length > 0 ? [Kdl.node("binds", [], made)] : [];
    }
    readonly property var bindLines: bindsOf(Binds.all.filter(a => binds[a.id]).map(a => Object.assign({}, a, { key: binds[a.id] })))
    function setBind(id: string, key: string): void {
        const next = Object.assign({}, binds);
        delete next[id];
        if (key !== "" && Binds.same(key) !== Binds.same(Binds.of(id)?.name ?? ""))
            next[id] = key;
        binds = next;
    }

    // --- windows kept out of a shared screen

    readonly property var blocks: nodes.filter(n => n.name === "window-rule" && Kdl.read(n, ["block-out-from"]) !== undefined)
    // whether the config hides this app already, whatever its title
    function blocked(app: string): bool {
        const meets = (m, app) => {
            if (Object.keys(m.props).some(k => k !== "app-id"))
                return false; // only some of its windows
            try {
                return new RegExp(m.props["app-id"] ?? "").test(app);
            } catch (error) {
                return false; // a pattern only niri understands
            }
        };
        return blocks.some(n => {
            const all = n.children.filter(c => c.name === "match");
            return (all.length === 0 || all.some(m => meets(m, app))) && !n.children.some(c => c.name === "exclude");
        });
    }
    function hide(app: string, on: bool): void {
        hidden = [...hidden.filter(a => a !== app), ...(on ? [app] : [])];
    }
    readonly property var blockLines: hidden.map(app => Kdl.node("window-rule", [], [
        Kdl.node("match", [], [], { "app-id": `^${app.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")}$` }),
        Kdl.node("block-out-from", ["screencast"])
    ]))

    // --- the lines

    function write(lines: var): string {
        if (!nix)
            return Kdl.kdl(lines);
        // a set has each name once, and there may be many of these
        return ["output", "window-rule"].includes(lines[0]?.name) ? lines.map(n => `{\n${Kdl.nix([n], "  ")}\n}`).join("\n") : Kdl.nix(lines);
    }
}
