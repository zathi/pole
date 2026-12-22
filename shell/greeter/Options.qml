pragma Singleton

import Quickshell

// Where the login finds things. The NixOS module sets the first three.
Singleton {
    // Each account's own folder, <looks>/<name>, that only it can write and the login
    // can read: Share.qml leaves the wallpaper there. Nobody opens a home folder.
    readonly property string looks: Quickshell.env("POLE_LOOKS") || "/var/cache/pole-greeter"
    // the login's own: who came in last, and to which session
    readonly property string state: Quickshell.env("POLE_GREETER_STATE") || "/var/lib/pole-greeter"
    readonly property string sessions: Quickshell.env("POLE_SESSIONS")
        || "/usr/local/share/wayland-sessions:/usr/share/wayland-sessions:/run/current-system/sw/share/wayland-sessions"
}
