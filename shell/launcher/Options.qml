pragma Singleton

import Quickshell
import qs.config

// What the person can choose about the launcher. The defaults of what Settings
// changes are in Config.
Singleton {
    // desktop ids, the first five are shown; empty means browser, terminal and files
    property list<string> pinned: []
    // where "search the web" goes; the words are added at the end
    readonly property string web: Config.now.webSearch
}
