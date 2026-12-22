pragma Singleton

import Quickshell

// What Settings will change (Phase 8: power, and lock & login). The defaults are
// the design's.
Singleton {
    // False until you have unlocked your own session with it once. While it is
    // false nothing locks by itself, and "loginctl unlock-session" typed on
    // another terminal opens the lock, as a way out. Once true, only the password does.
    property bool proven: false

    property bool standby: true
    property real standbyAfter: 5 // minutes: 2, 5 or 10
    property real lockAfter: 10 // minutes; 0 is never
    property bool lockOnSuspend: true
    property bool media: true // the music pill on the lock
    property bool count: true // how many notifications wait
}
