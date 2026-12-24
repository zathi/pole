import Quickshell
import Quickshell.Io
import qs.debug
import qs.dialogs
import qs.gallery
import qs.island
import qs.launcher
import qs.lock
import qs.mod
import qs.panels
import qs.pills
import qs.services
import qs.settings
import qs.theme
import qs.wallpaper

// Each surface lives in its own folder and declares its own IPC there, so this
// file only lists them.
ShellRoot {
    Theme {}
    Wallpaper {}
    Fonts {}
    Island {}
    Pills {}
    Panels {}
    Launcher {}
    Dialogs {}
    Lock {}
    Settings {}
    Mod {}

    Gallery {}
    Debug {}

    IpcHandler {
        target: "test"

        function ping(): string {
            return "pong";
        }
    }

    IpcHandler {
        target: "transfers"

        function report(id: string, name: string, done: real, total: real): void {
            Transfers.report(id, name, done, total);
        }

        function finish(id: string): string {
            return Transfers.finish(id) ? id : "nothing is running with that id";
        }
    }
}
