pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services
import qs.settings
import "Kdl.js" as Kdl
import "Screens.js" as Screens

// niri's config, read and never written, and what was chosen here in its place. The
// choices wait in the draft and are kept with the rest, but niri does not have them
// yet: Pole will write them to a file of its own for it to include.
Singleton {
    id: root

    readonly property string path: Quickshell.env("NIRI_CONFIG") || Quickshell.env("HOME") + "/.config/niri/config.kdl"
    property var nodes: []
    property string why: "" // why it could not be read

    property var outputs: [] // as niri sends them
    property string outputsWhy: ""
    property bool touchpad: false

    // the choices, as in Config
    readonly property var displays: Draft.base.niriScreens
    readonly property var windows: Draft.base.niriWindows
    readonly property var input: Draft.base.niriInput
    readonly property var binds: Object.keys(Draft.base.niriKeys).filter(id => typeof Draft.base.niriKeys[id] === "string")
        .reduce((all, id) => Object.assign(all, { [id]: Draft.base.niriKeys[id] }), {})
    readonly property var hidden: Draft.base.niriHidden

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
            throw new Error("there is no file at " + path.replace(Quickshell.env("HOME") + "/", "~/"));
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

    // a rate as people know it, "144 Hz"; with its decimals where two would read the same
    function hertz(screen: var, rate: int): string {
        const near = v => Math.round(v / 1000);
        const twin = screen.modes.some(m => m.refresh_rate !== rate && near(m.refresh_rate) === near(rate)
            && `${m.width}x${m.height}` === screen.mode);
        return `${twin && rate % 1000 ? (rate / 1000).toFixed(2) : near(rate)} Hz`;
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
    readonly property var screens: kept.map(s => sized(Object.assign({}, s, possible(s, displays[s.name]))))
    readonly property var off: outputs.filter(o => !o.logical)

    // what was chosen for a screen, without what it cannot do: it may be another one now
    function possible(screen: var, chosen: var): var {
        const all = Config.isSet(chosen) ? chosen : {};
        const able = {
            mode: v => screen.modes.some(m => `${m.width}x${m.height}` === v),
            rate: v => screen.modes.some(m => m.refresh_rate === v && `${m.width}x${m.height}` === (all.mode ?? screen.mode)),
            scale: v => v > 0,
            transform: v => /^(normal|90|180|270|flipped(-90|-180|-270)?)$/.test(v),
            vrr: v => ["off", "on demand", "on"].includes(v)
        };
        return facts.filter(f => typeof all[f] === typeof screen[f] && (!able[f] || able[f](all[f])))
            .reduce((one, f) => Object.assign(one, { [f]: all[f] }), {});
    }
    function sized(screen: var): var {
        const [w, h] = screen.mode.split("x").map(n => Math.round(Number(n) / screen.scale));
        const side = /90|270/.test(screen.transform);
        return Object.assign(screen, { w: side ? h : w, h: side ? w : h });
    }
    readonly property var facts: ["mode", "rate", "scale", "transform", "vrr", "x", "y"]
    // only what differs from now is kept as a choice
    function choose(next: var): void {
        // one that is not plugged in keeps its own
        const away = Object.keys(displays).filter(name => !kept.some(k => k.name === name)).reduce((all, name) => Object.assign(all, { [name]: displays[name] }), {});
        Draft.put({ niriScreens: next.reduce((all, s) => {
            const was = kept.find(k => k.name === s.name);
            const changed = facts.filter(f => s[f] !== was[f]);
            if (changed.length > 0)
                all[s.name] = changed.reduce((one, f) => Object.assign(one, { [f]: s[f] }), {});
            return all;
        }, away) });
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

    // --- keyboard, mouse and touchpad

    // what the config says at "mouse/accel-speed", or undefined
    function written(name: string): var {
        return nodes.filter(n => n.name === "input").map(n => Kdl.read(n, name.split("/"))).filter(v => v !== undefined).pop();
    }
    function inputValue(name: string, usual: var): var {
        return typeof input[name] === typeof usual ? input[name] : written(name) ?? usual;
    }
    function setInput(name: string, value: var, usual: var): void {
        Draft.putIn("niriInput", name, value !== (written(name) ?? usual) ? value : undefined);
    }
    // --- windows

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
        return typeof windows[name] === typeof windowWas[name] ? windows[name] : windowWas[name];
    }
    function setWindow(name: string, value: var): void {
        Draft.putIn("niriWindows", name, value !== windowWas[name] ? value : undefined);
        Draft.show("niriWindows", "");
    }

    // --- binds

    readonly property var bound: nodes.filter(n => n.name === "binds").reduce((all, n) => all.concat(n.children), [])
    function setBind(id: string, key: string): void {
        Draft.putIn("niriKeys", id, key !== "" && Binds.same(key) !== Binds.same(Binds.of(id)?.name ?? "") ? key : undefined);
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
        Draft.put({ niriHidden: [...hidden.filter(a => a !== app), ...(on ? [app] : [])].sort() });
    }
}
