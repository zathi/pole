pragma Singleton

import Quickshell
import qs.config

// What Settings changes. The defaults are in Config.
Singleton {
    // False until you have unlocked your own session with it once. While it is
    // false nothing locks by itself, and "loginctl unlock-session" typed on
    // another terminal opens the lock, as a way out. Once true, only the password does.
    readonly property bool proven: Config.now.lockByItself

    readonly property bool standby: Config.now.standby
    readonly property real standbyAfter: Config.now.standbyAfter // minutes: 2, 5 or 10
    readonly property real lockAfter: Config.now.lockAfter // minutes; 0 is never
    readonly property bool lockOnSuspend: Config.now.lockOnSuspend
    readonly property bool media: Config.now.lockMedia // the music pill on the lock
    readonly property bool followsTheme: Config.now.lockFollowsTheme // dark otherwise
    readonly property real dimAfter: Config.now.dimAfter // minutes; 0 is never
    readonly property real suspendAfter: Config.now.suspendAfter // minutes; 0 is never
    readonly property bool says: Config.now.lockText // what the last of them says
    readonly property bool count: Config.now.lockCount // how many notifications wait
}
