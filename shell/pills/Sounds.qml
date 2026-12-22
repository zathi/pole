pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.services

// The sound an app is making. PipeWire knows the process that plays, which is
// often a child of the one with the window, so the parents are followed up. Some
// streams carry no process, only the name of their app.
Singleton {
    id: root

    readonly property list<PwNode> streams: Pipewire.nodes.values.filter(n => n.type === PwNodeType.AudioOutStream)

    function of(app: var): var {
        const owners = app.windows.map(id => Niri.windows[id]?.pid).filter(pid => pid > 0);
        const plain = text => (text ?? "").toLowerCase().replace(/\.desktop$/, "");
        const names = [app.key, app.name, ...app.windows.map(id => Niri.windows[id]?.app_id)].map(plain);
        return streams.filter(n => {
            if (!n.properties["application.process.id"])
                return app.windows.length > 0 && ["application.id", "application.icon-name", "application.name"]
                    .some(key => n.properties[key] && names.includes(plain(n.properties[key])));
            const seen = [];
            for (let pid = Number(n.properties["application.process.id"]); pid > 1 && !seen.includes(pid); pid = parent(pid)) {
                if (owners.includes(pid))
                    return true;
                seen.push(pid);
            }
            return false;
        });
    }
    function muted(nodes: var): bool {
        return nodes.length > 0 && nodes.every(n => n.audio?.muted ?? false);
    }
    function mute(nodes: var, on: bool): void {
        for (const n of nodes)
            if (n?.audio)
                n.audio.muted = on;
    }

    function parent(pid: int): int {
        const file = reader.createObject(root, { path: `/proc/${pid}/status` });
        const found = file.text().match(/^PPid:\s*(\d+)/m);
        file.destroy();
        return Number(found?.[1] ?? 0);
    }

    Component {
        id: reader

        FileView {
            blockAllReads: true
            printErrors: false
        }
    }

    // a node says nothing about itself until something tracks it
    PwObjectTracker {
        objects: root.streams
    }
}
