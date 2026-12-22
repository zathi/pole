pragma Singleton

import Quickshell

// What Settings will change in Phase 8, with the defaults of the design.
Singleton {
    property string bottom: "reserve" // or "auto", or "off"
    property bool identity: false // "show user and host"
    property list<string> dock: [] // pinned apps, by desktop id
}
