pragma Singleton

import Quickshell
import qs.config

// What Settings changes. The defaults are in Config.
Singleton {
    readonly property string folder: Config.now.wallpaperFolder
}
