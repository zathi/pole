pragma Singleton

import Quickshell
import Quickshell.Services.SystemTray

// The menu of an app on the pill: which one, and where. It opens in a window of
// its own, because the strip is too short for it.
Singleton {
    property SystemTrayItem item: null
    property string output
    property real right // where its right edge goes, in screen px

    function ask(app: SystemTrayItem, screen: string, x: real): void {
        output = screen;
        right = x;
        item = app;
    }
}
