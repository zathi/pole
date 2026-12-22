pragma Singleton

import Quickshell
import qs
import qs.config
import qs.services

// Whether what is yours alone stays off the screen now. A surface asks
// Privacy.hides("notifications") and shows a plain line in its place.
Singleton {
    // somebody may be watching: a shared screen, or a recording
    readonly property bool watched: Casts.live || Shared.recording > 0
    readonly property bool on: Config.now.privacyMode === "on" || Config.now.privacyMode === "sharing" && watched

    readonly property list<string> kinds: ["notifications", "clipboard", "calendar", "networks", "music", "recents"]

    function hides(kind: string): bool {
        return on && Config.now.hides.includes(kind);
    }
}
