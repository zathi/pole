pragma Singleton

import Quickshell

// What Settings will change (Phase 8: appearance).
Singleton {
    property string folder: Quickshell.env("HOME") + "/Pictures/wallpapers"
}
