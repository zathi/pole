pragma Singleton

import Quickshell
import qs.config

// What Settings changes. The defaults are in Config.
Singleton {
    readonly property string bottom: Config.now.bottomPills // reserve, auto, off
    readonly property bool identity: Config.now.showIdentity // "show user and host"
}
