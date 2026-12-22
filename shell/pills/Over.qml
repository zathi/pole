pragma Singleton

import Quickshell
import Quickshell.Services.SystemTray

// Whose menu is open, and where: a background app's, or an app's of the dock. It
// opens in a window of its own, because the strip is too short for it.
Singleton {
    property SystemTrayItem item: null
    property string app // the key of a dock app
    property string output
    property real at // the right edge of a background app, the middle of a dock app, from the left of its screen
    readonly property bool open: item !== null || app !== ""

    function ask(tray: SystemTrayItem, screen: string, x: real): void {
        close();
        output = screen;
        at = x;
        item = tray;
    }
    function askApp(key: string, screen: string, x: real): void {
        close();
        output = screen;
        at = x;
        app = key;
    }
    function close(): void {
        item = null;
        app = "";
    }
}
