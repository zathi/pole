pragma Singleton

import Quickshell

// What the person can choose about the launcher. Settings connects these in Phase 8.
Singleton {
    // desktop ids, the first five are shown; empty means browser, terminal and files
    property list<string> pinned: []
    // where "search the web" goes; the words are added at the end
    property string web: "https://duckduckgo.com/?q="
}
