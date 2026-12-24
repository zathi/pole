pragma Singleton

import Quickshell

// When the notifications were last open. What came after it is new.
Singleton {
    property date last: new Date(0)
}
