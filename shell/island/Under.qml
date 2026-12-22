import QtQuick
import qs.services
import qs.island

// What is under the island on one screen, which decides its shape in Auto.
QtObject {
    id: root

    required property string output
    required property real screenWidth
    required property real screenHeight
    required property real k

    readonly property var workspace: Niri.workspaces.find(w => w.output === output && w.is_active) ?? null
    readonly property var active: Niri.windows[workspace?.active_window_id ?? -1] ?? null

    // a window as big as the whole screen covers the top strip too
    readonly property bool fullscreen: !Niri.overview && active !== null && !active.is_floating
        && active.layout.window_size[0] >= screenWidth && active.layout.window_size[1] >= screenHeight

    readonly property bool game: fullscreen
        && (/^(steam_app_\d+|gamescope)$/.test(active.app_id ?? "") || Options.games.includes(active.app_id))

    readonly property bool window: {
        if (!workspace || Niri.overview)
            return false;
        const half = Spec.restWidth * k / 2;
        const over = (x, width) => x < screenWidth / 2 + half && x + width > screenWidth / 2 - half;
        const scrolled = Niri.views[workspace.id]?.x ?? 0;
        return Niri.columns(workspace.id).some(c => over(c.x - scrolled, c.width))
            || Niri.floating(workspace.id).some(w => {
                const [x, y] = w.layout.tile_pos_in_workspace_view;
                return y < (Spec.top + Spec.restHeight) * k && over(x, w.layout.tile_size[0]);
            });
    }

    // What the windows keep clear of the top, for 2 px between them and the island at
    // rest. In Auto it hangs whenever a window is under it, so that is the one that
    // counts, and no window moves when it changes shape.
    readonly property real reserve: Math.max(0, Math.ceil(
        ((Options.shape === "island" ? Spec.top : 0) + Spec.restHeight) * k + Spec.windowGap - gap))
    // niri adds its own gap to that, except around a window maximized to the edges, the
    // only one as wide as the screen that is not fullscreen
    readonly property real gap: {
        const view = Niri.views[workspace?.id]?.x ?? 0;
        const edges = workspace && Niri.columns(workspace.id).some(c => c.width >= screenWidth
            && c.tiles[0].layout.tile_size[1] < screenHeight && c.x + c.width > view && c.x < view + screenWidth);
        return edges ? 0 : Niri.gap;
    }

    readonly property bool hangs: Options.shape === "notch" || (Options.shape === "auto" && (window || fullscreen))
}
