pragma Singleton

import Quickshell
import Quickshell.Wayland
import qs.services

// Whether a window has a whole screen to itself. niri gives only its size, and one
// maximized to the edges can be as large; Wayland says which are fullscreen, but
// not which of niri's windows they are. Together they answer it.
Singleton {
    function on(output: string): bool {
        const screen = Quickshell.screens.find(s => s.name === output);
        const id = Niri.on(output).find(w => w.is_active)?.active_window_id;
        const window = Niri.windows[id];
        const size = window?.layout.tile_size;
        return !!screen && !!size && size[0] >= screen.width && size[1] >= screen.height
            && ToplevelManager.toplevels.values.some(t =>
                t.fullscreen && t.appId === window.app_id && t.title === window.title);
    }
}
