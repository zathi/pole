pragma Singleton

import Quickshell
import qs.config

// What Settings changes. The defaults are in Config.
Singleton {
    readonly property string folder: Config.now.wallpaperFolder
    readonly property int every: Config.now.wallpaperEvery // minutes; 0 is only by hand
    readonly property bool random: Config.now.wallpaperOrder === "random"
    readonly property string fit: Config.now.wallpaperFit
    readonly property string change: Config.now.wallpaperChange
}
