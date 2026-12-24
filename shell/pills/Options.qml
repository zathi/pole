pragma Singleton

import Quickshell
import qs
import qs.config

// What Settings changes. The defaults are in Config.
Singleton {
    readonly property string bottom: Config.now.shelf ? Config.now.bottomPills : "off" // reserve, auto, off
    readonly property list<string> off: Config.now.pillsOff // screens without them
    readonly property int linger: Config.now.pillsLinger * 1000 // after the pointer leaves
    readonly property string icons: Config.now.dockIcons // small, medium, large
    readonly property bool grows: Config.now.dockGrows
    readonly property string shows: Config.now.dockShows // all, screen, pinned
    readonly property bool previews: Config.now.windowPreviews
    readonly property int previewAfter: Config.now.previewAfter * 1000
    readonly property bool lit: Config.now.shelfLit // the dock and the corner; never the minimap
    readonly property bool floats: Config.now.shelfFloats // all three, so they stay in line
    // the shelf's own shape on a screen: the island's, unless it always floats. What sits
    // above the shelf asks this, and not the island
    function hangs(output: string): bool {
        return !floats && (Shared.hanging[output] ?? false);
    }
    readonly property bool minimap: Config.now.minimap
    readonly property list<string> cornerOff: Config.now.cornerOff // parts of the corner that are not there
    readonly property bool identity: Config.now.showIdentity // "show user and host"
}
