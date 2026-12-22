import QtQuick
import Quickshell
import qs.kit
import qs.kit as Kit
import qs.services
import qs.pills

// The workspaces of one monitor: the active one in the middle with its windows to
// scale, the previous and the next as thin bands. From the shell before this one,
// where it was drawn; only the kerb and the right click are new.
Base {
    id: root

    required property string output
    required property int screenWidth
    required property int screenHeight

    readonly property int gap: Spec.mapGap
    readonly property var rows: Spec.mapRows

    readonly property var shown: {
        const all = Niri.on(output);
        const i = all.findIndex(w => w.is_active);
        return [all[i - 1] ?? null, all[i] ?? null, i < 0 ? null : all[i + 1] ?? null];
    }

    // everything there is to draw, in map px: blocks by window id, and the frame
    readonly property var map: {
        const blocks = {};
        const cut = [false, false, false]; // the row goes on past the right edge
        let frame = 0;
        let frameWidth = 0;
        let cutLeft = false;

        const at = x => Math.round(x * Spec.mapScale);
        const size = w => Math.max(Spec.mapBlockMin, Math.round((w + Niri.gap) * Spec.mapScale) - gap);

        shown.forEach((ws, r) => {
            if (!ws)
                return;
            const strip = Niri.columns(ws.id);
            const row = rows[r];

            if (r !== 1) {
                for (const c of strip) {
                    const x = at(c.x);
                    const w = size(c.width);
                    cut[r] = cut[r] || x + w > Spec.mapInner + gap;
                    for (const t of c.tiles)
                        blocks[t.id] = { x, y: row.y, w, h: row.h, z: 0, color: "text.disabled" };
                }
                return;
            }

            const view = Niri.views[ws.id]?.x ?? -Niri.gap;
            const seen = c => Math.min(c.x + c.width, view + screenWidth) - Math.max(c.x, view);
            // a sliver, no wider than the niri gaps, does not count as on screen
            const sliver = 2 * Niri.gap;
            const before = c => c.x + c.width <= view + sliver;
            const after = c => c.x >= view + screenWidth - sliver;

            // the frame takes its own gap on each side
            const push = strip.some(before) ? gap : 0;
            const inner = at(view + Niri.gap) + push;
            const innerWidth = at(screenWidth + Niri.gap) - gap;
            const place = c => at(c.x) + (before(c) ? 0 : after(c) ? push + gap : push);

            const last = strip[strip.length - 1];
            const start = Math.min(inner, strip.length ? place(strip[0]) : inner);
            const end = Math.max(inner + innerWidth, last ? place(last) + size(last.width) : 0);

            // a strip longer than the map slides along, with the frame in the middle
            let slide = start;
            if (end - start > Spec.mapInner)
                slide = Math.max(start, Math.min(end - Spec.mapInner, inner - Math.round((Spec.mapInner - innerWidth) / 2)));
            cutLeft = slide > start;
            cut[1] = end - slide > Spec.mapInner;
            frame = inner - slide;
            frameWidth = innerWidth;

            for (const c of strip) {
                const x = place(c) - slide;
                const w = size(c.width);
                const total = c.tiles.reduce((sum, t) => sum + t.layout.tile_size[1], 0);
                const tabbed = c.tiles.length > 1 && total > screenHeight; // all in the same place
                const between = c.tiles.length > 3 ? Spec.mapTileGapSmall : Spec.mapTileGap;
                const room = row.h - between * (c.tiles.length - 1);
                const onScreen = seen(c) >= Math.min(c.width, screenWidth) / 2;
                let above = 0;

                c.tiles.forEach((t, i) => {
                    const active = t.id === ws.active_window_id;
                    const top = Math.round(room * above / total) + between * i;
                    above += t.layout.tile_size[1];
                    const bottom = Math.round(room * above / total) + between * i;
                    blocks[t.id] = {
                        x, w,
                        y: row.y + (tabbed ? 0 : top),
                        h: tabbed ? row.h : Math.max(1, bottom - top),
                        z: active ? 1 : 0,
                        color: active ? "text.primary" : onScreen ? "data.3" : "line.default"
                    };
                });
            }

            for (const t of Niri.floating(ws.id)) {
                const [left, top] = t.layout.tile_pos_in_workspace_view;
                const w = Math.min(innerWidth, size(t.layout.tile_size[0]));
                const h = Math.max(Spec.mapBlockMin, Math.min(row.h, Math.round(t.layout.tile_size[1] / screenHeight * row.h)));
                const active = t.id === ws.active_window_id;
                blocks[t.id] = {
                    x: frame + Math.max(0, Math.min(innerWidth - w, at(left))),
                    y: row.y + Math.max(0, Math.min(row.h - h, Math.round(top / screenHeight * row.h))),
                    w, h,
                    z: active ? 3 : 2,
                    floating: true,
                    color: active ? "text.primary" : "data.3"
                };
            }
        });

        return { blocks, frame, frameWidth, cut, cutLeft };
    }

    // what is under a point: a window, or the workspace of that row. The bands are
    // only 4 px tall, so each row answers for all the height around it.
    function hit(x: real, y: real): var {
        const r = y < rows[1].y - gap ? 0 : y < rows[1].y + rows[1].h + gap ? 1 : 2;
        const ws = shown[r];
        if (!ws)
            return null;

        const px = x - Spec.mapX;
        let best = null;
        for (const [key, b] of Object.entries(map.blocks)) {
            const id = Number(key);
            if (Niri.windows[id]?.workspace_id !== ws.id)
                continue;
            // only the part inside the map; the gaps belong to the nearest window
            const left = Math.max(-gap, b.x);
            const right = Math.min(Spec.mapInner + gap, b.x + b.w);
            if (right <= left)
                continue;
            const dx = Math.max(0, left - px, px - right);
            const dy = r === 1 ? Math.max(0, b.y - y, y - b.y - b.h) : 0;
            const far = Math.hypot(dx, dy);
            // windows in the same place: the one on top, or the last used there
            const rank = b.z + (id === ws.active_window_id ? 0.5 : 0);
            if (dx <= 2 * gap && (!best || far < best.far || (far === best.far && rank > best.rank)))
                best = { id, far, rank };
        }
        return { workspace: ws.id, window: best?.id ?? -1, row: r };
    }

    function press(x: real, y: real): void {
        const on = hit(x, y);
        if (on && on.window >= 0)
            Niri.focusWindow(on.window);
        else if (on && on.row !== 1)
            Niri.focusWorkspace(on.workspace);
    }

    // down goes to the workspace below, up to the one above; past the last one
    // niri stays where it is and the kerb takes the push
    function step(down: bool): void {
        const ws = shown[down ? 2 : 0];
        if (ws) {
            Niri.focusWorkspace(ws.id);
        } else if (shown[1]) {
            (down ? last : first).step();
            settle.restart();
        }
    }

    side: Qt.AlignLeft
    outlined: false
    below: Spec.mapEdge
    implicitWidth: Spec.mapWidth
    implicitHeight: Spec.mapHeight

    // one mark per workspace; the active one is purple, and taller
    Repeater {
        model: 3

        Rectangle {
            required property int index

            x: Spec.mapMarkX
            y: root.rows[index].y
            width: Spec.mapMarkWidth
            height: root.rows[index].h
            radius: width / 2
            color: Spec.mapInk[index === 1 ? "signal.select" : "text.disabled"]
            visible: root.shown[index] !== null
        }
    }

    // the end of the active mark, stretched, where there is no workspace to go to
    Kerb {
        id: first
        x: Spec.mapMarkX + (Spec.mapMarkWidth - width) / 2
        y: root.rows[1].y - (width + height) / 2
        rotation: -90
    }
    Kerb {
        id: last
        x: Spec.mapMarkX + (Spec.mapMarkWidth - width) / 2
        y: root.rows[1].y + root.rows[1].h + (width - height) / 2
        rotation: 90
    }
    Timer {
        id: settle
        interval: Kit.Spec.kerbWheelHold
        onTriggered: { first.release(); last.release(); }
    }

    Item {
        x: Spec.mapX - root.gap
        width: Spec.mapInner + 2 * root.gap
        height: parent.height
        clip: true

        Item {
            x: root.gap
            width: Spec.mapInner
            height: parent.height

            Repeater {
                // ids, so a window keeps its block and the block can travel
                model: ScriptModel {
                    values: Object.keys(root.map.blocks)
                }

                Rectangle {
                    id: block

                    required property string modelData
                    // a closing window has no entry for an instant
                    property var spot: root.map.blocks[modelData] ?? { x: 0, y: 0, w: 0, h: 0, z: 0, color: "bg.float" }

                    x: spot.x
                    y: spot.y
                    z: spot.z
                    width: spot.w
                    height: spot.h
                    radius: Math.min(height > root.rows[0].h ? Spec.mapBlockRadius : Spec.mapBlockRadiusSmall, width / 2, height / 2)
                    color: Spec.mapInk[spot.color]

                    Behavior on x { Morph {} }
                    Behavior on y { Morph {} }
                    Behavior on width { Morph {} }
                    Behavior on height { Morph {} }
                    Behavior on color { ColorAnimation { duration: Motion.fade } }

                    NumberAnimation on opacity {
                        from: 0
                        to: 1
                        duration: Motion.fade
                    }

                    // keeps a floating window apart from what is under it
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: -Spec.hairline
                        z: -1
                        radius: parent.radius + Spec.hairline
                        color: Spec.mapInk["bg.float"]
                        visible: block.spot.floating ?? false
                    }
                }
            }

            // what is on screen
            Rectangle {
                x: root.map.frame - root.gap
                y: root.rows[1].y - root.gap
                z: 4
                width: root.map.frameWidth + 2 * root.gap
                height: root.rows[1].h + 2 * root.gap
                radius: Spec.mapFrameRadius
                color: "transparent"
                border.width: Spec.mapFrameLine
                border.color: Spec.mapInk["text.tertiary"]
                visible: root.shown[1] !== null

                Behavior on x { Morph {} }
            }
        }

        // a row that goes on past the map fades out
        Repeater {
            model: 3

            Fade {
                required property int index
                anchors.right: parent.right
                y: root.rows[index].y
                height: root.rows[index].h
                visible: root.map.cut[index]
            }
        }

        Fade {
            y: root.rows[1].y
            height: root.rows[1].h
            rotation: 180
            visible: root.map.cutLeft
        }
    }

    component Fade: Rectangle {
        width: Spec.mapFade
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Qt.alpha(Spec.mapInk["bg.float"], 0) }
            GradientStop { position: 1; color: Spec.mapInk["bg.float"] }
        }
    }

    MouseArea {
        property real turned: 0 // wheel travel not used yet
        readonly property point at: mapToItem(root, mouseX, mouseY)

        parent: root.touch
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: (root.hit(at.x, at.y)?.window ?? -1) >= 0 ? Qt.PointingHandCursor : Qt.ArrowCursor

        onClicked: event => {
            const spot = mapToItem(root, event.x, event.y);
            if (event.button === Qt.RightButton)
                Niri.toggleOverview();
            else
                root.press(spot.x, spot.y);
        }
        onExited: turned = 0

        onWheel: wheel => {
            const delta = wheel.angleDelta.y;
            // one workspace at a time, however fast the wheel turns
            if (!delta || cooldown.running)
                return;
            turned = turned * delta < 0 ? delta : turned + delta;
            if (Math.abs(turned) < Spec.mapNotch)
                return;
            root.step(turned < 0);
            turned = 0;
            cooldown.start();
        }

        Timer {
            id: cooldown
            interval: Spec.mapCooldown
        }
    }
}
