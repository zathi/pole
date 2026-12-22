pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Live workspaces and windows, straight from the niri socket.
Singleton {
    id: root

    readonly property bool available: events.connected && loaded
    readonly property string why: available ? "" : path === "" ? "niri is not running" : "niri does not answer"
    readonly property string path: Quickshell.env("NIRI_SOCKET") ?? ""

    property bool loaded: false // the first list of workspaces is in
    property var workspaces: [] // as niri sends them
    property var windows: ({}) // by id
    property var views: ({}) // by workspace id: { x, active }, see track()
    property var casts: [] // every screen stream; is_active when someone is watching it
    property var layouts: [] // keyboard layouts, by name
    property int layout: 0
    property bool overview: false

    readonly property var focusedWindow: Object.values(windows).find(w => w.is_focused) ?? null
    readonly property var focusedWorkspace: workspaces.find(w => w.is_focused) ?? null

    // niri does not send its layout settings, so they are read from its config
    property int gap: 16 // niri's default
    property bool centersSingle: false

    // workspaces of one monitor, top to bottom
    function on(output: string): var {
        return workspaces.filter(w => w.output === output).sort((a, b) => a.idx - b.idx);
    }

    // the scrolling strip of a workspace, left to right, in screen px
    function columns(workspace: int): var {
        const found = {};
        for (const w of Object.values(windows)) {
            const pos = w.layout.pos_in_scrolling_layout;
            if (w.workspace_id === workspace && !w.is_floating && pos)
                found[pos[0]] = [...(found[pos[0]] ?? []), w];
        }
        let x = 0;
        return Object.keys(found).map(Number).sort((a, b) => a - b).map(i => {
            const tiles = found[i].sort((a, b) =>
                a.layout.pos_in_scrolling_layout[1] - b.layout.pos_in_scrolling_layout[1]);
            const column = { x, width: Math.max(...tiles.map(t => t.layout.tile_size[0])), tiles };
            x += column.width + gap;
            return column;
        });
    }

    function floating(workspace: int): var {
        return Object.values(windows).filter(w =>
            w.workspace_id === workspace && w.is_floating && w.layout.tile_pos_in_workspace_view);
    }

    function focusWindow(id: int): void {
        act({ FocusWindow: { id } });
    }

    // also moves the focus to the monitor of that workspace
    function focusWorkspace(id: int): void {
        act({ FocusWorkspace: { reference: { Id: id } } });
    }

    function toggleOverview(): void {
        act({ ToggleOverview: {} });
    }

    // any niri action, as its IPC writes it
    function act(action: var): void {
        if (!actions.connected)
            return;
        actions.write(JSON.stringify({ Action: action }) + "\n");
        actions.flush();
    }

    // niri does not say how far a workspace is scrolled. It does follow a fixed rule,
    // scroll as little as needed to show the active column, so follow the same rule
    // here. Scrolling by hand (centre column, touchpad) is not seen until the next
    // focus change that moves the view.
    function track(): void {
        const next = {};
        for (const ws of workspaces) {
            const strip = columns(ws.id);
            const width = Quickshell.screens.find(s => s.name === ws.output)?.width ?? 0;
            const holds = id => strip.find(c => c.tiles.some(t => t.id === id));
            const old = views[ws.id];
            const before = old ? holds(old.active) : undefined;
            const column = holds(ws.active_window_id) ?? before ?? strip[0];

            if (!column || !width) {
                next[ws.id] = { x: -gap, active: -1, at: 0 };
                continue;
            }

            // columns added or removed on the left do not move what is on screen
            let x = old ? old.x + (before ? before.x - old.at : 0) : -gap;
            const pad = Math.max(0, Math.min(gap, (width - column.width) / 2));
            const left = column.x - pad;
            const right = column.x + column.width + pad - width;

            if (column.width >= width)
                x = column.x;
            else if (strip.length === 1 && centersSingle)
                x = column.x - (width - column.width) / 2;
            else if (x > left || x < right)
                x = Math.abs(x - left) <= Math.abs(x - right) ? left : right;

            const active = column.tiles.find(t => t.id === ws.active_window_id) ?? column.tiles[0];
            next[ws.id] = { x, active: active.id, at: column.x };
        }
        views = next;
    }

    function patchWindow(id: int, change: var): void {
        if (windows[id])
            windows = Object.assign({}, windows, { [id]: Object.assign({}, windows[id], change) });
    }

    function patchWorkspace(id: int, change: var): void {
        workspaces = workspaces.map(w => w.id === id ? Object.assign({}, w, change) : w);
    }

    // one window is focused at most; null when none is
    function focusOnly(all: var, id: var): var {
        return byId(Object.values(all).map(w =>
            w.is_focused === (w.id === id) ? w : Object.assign({}, w, { is_focused: w.id === id })));
    }

    function byId(list: var): var {
        return list.reduce((all, w) => {
            all[w.id] = w;
            return all;
        }, {});
    }

    readonly property var handlers: ({
        WorkspacesChanged: data => {
            workspaces = data.workspaces;
            loaded = true;
        },
        WorkspaceActivated: data => {
            const output = workspaces.find(w => w.id === data.id)?.output;
            workspaces = workspaces.map(w => Object.assign({}, w, {
                is_active: w.output === output ? w.id === data.id : w.is_active,
                is_focused: data.focused ? w.id === data.id : w.is_focused
            }));
        },
        WorkspaceActiveWindowChanged: data =>
            patchWorkspace(data.workspace_id, { active_window_id: data.active_window_id }),
        WorkspaceUrgencyChanged: data => patchWorkspace(data.id, { is_urgent: data.urgent }),
        WindowsChanged: data => windows = byId(data.windows),
        WindowOpenedOrChanged: data => {
            const all = Object.assign({}, windows, { [data.window.id]: data.window });
            windows = data.window.is_focused ? focusOnly(all, data.window.id) : all;
        },
        WindowClosed: data => {
            const left = Object.assign({}, windows);
            delete left[data.id];
            windows = left;
        },
        WindowFocusChanged: data => windows = focusOnly(windows, data.id),
        WindowUrgencyChanged: data => patchWindow(data.id, { is_urgent: data.urgent }),
        WindowLayoutsChanged: data => {
            const moved = Object.assign({}, windows);
            for (const [id, layout] of data.changes)
                if (moved[id])
                    moved[id] = Object.assign({}, moved[id], { layout });
            windows = moved;
        },
        KeyboardLayoutsChanged: data => {
            layouts = data.keyboard_layouts.names;
            layout = data.keyboard_layouts.current_idx;
        },
        KeyboardLayoutSwitched: data => layout = data.idx,
        OverviewOpenedOrClosed: data => overview = data.is_open,
        CastsChanged: data => casts = data.casts,
        CastStartedOrChanged: data =>
            casts = casts.filter(c => c.stream_id !== data.cast.stream_id).concat([data.cast]),
        CastStopped: data => casts = casts.filter(c => c.stream_id !== data.stream_id),
        ConfigLoaded: () => config.reload()
    })

    function handle(event: var): void {
        const kind = Object.keys(event)[0];
        if (!handlers[kind])
            return;
        handlers[kind](event[kind]);
        // one change arrives as several events: read the strip once they are all in
        Qt.callLater(track);
    }

    function forget(): void {
        loaded = false;
        overview = false;
        workspaces = [];
        windows = {};
        casts = [];
        layouts = [];
    }

    onGapChanged: Qt.callLater(track)
    onCentersSingleChanged: Qt.callLater(track)

    FileView {
        id: config
        path: Quickshell.env("NIRI_CONFIG") || Quickshell.env("HOME") + "/.config/niri/config.kdl"
        printErrors: false
        onLoaded: {
            const lines = text();
            root.gap = Number(lines.match(/^\s*gaps\s+([\d.]+)/m)?.[1] ?? 16);
            root.centersSingle = /^\s*always-center-single-column\s*($|;|\/\/|true)/m.test(lines);
        }
    }

    Socket {
        id: events
        path: root.path
        connected: root.path !== ""
        parser: SplitParser {
            onRead: line => root.handle(JSON.parse(line))
        }
        onConnectionStateChanged: {
            if (connected) {
                write('"EventStream"\n');
                flush();
            } else {
                root.forget();
                if (root.path !== "")
                    retry.restart();
            }
        }
    }

    // the socket above only listens once it asked for events
    Socket {
        id: actions
        path: root.path
        connected: root.path !== ""
        parser: SplitParser {
            onRead: line => {
                const reply = JSON.parse(line);
                if (reply.Err)
                    console.warn("niri:", reply.Err);
            }
        }
        onConnectionStateChanged: if (!connected && root.path !== "") retry.restart()
    }

    Timer {
        id: retry
        interval: Steps.retry
        onTriggered: events.connected = actions.connected = true
    }
}
