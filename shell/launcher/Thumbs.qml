pragma Singleton

import QtQuick
import QtCore
import Quickshell
import Quickshell.Io
import qs
import qs.services
import qs.launcher

// The wallpapers' small copies, in ~/.cache/pole/wallpapers. Made when Pole
// starts; checked again when the list changes and each time the launcher opens, once it
// has: a picture can change and keep its name.
Singleton {
    id: root

    property var small: ({}) // by picture: its small copy, or "-" when there is none
    property bool idle: true // whoever has none by now will not get one
    property bool again: false
    // the tiles show them larger
    readonly property var size: Options.tiles ? [2 * Spec.tilePictureWidth, 2 * Spec.tilePicture] : [2 * Spec.imageWidth, 2 * Spec.imageHeight]
    onSizeChanged: look()

    // what to show for a picture; "" while its small copy is being made
    function of(picture: string): string {
        const copy = small[picture] ?? (idle ? "-" : "");
        const path = copy === "-" ? picture : copy;
        return path === "" ? "" : "file://" + path.split("/").map(encodeURIComponent).join("/");
    }
    function look(): void {
        if (Shared.wallpapers.length === 0)
            return;
        if (maker.running) {
            again = true;
            return;
        }
        idle = false;
        maker.program = ["bash", Quickshell.shellPath("launcher/thumbs.sh"),
            StandardPaths.writableLocation(StandardPaths.GenericCacheLocation).toString().replace("file://", "") + "/pole/wallpapers",
            ...size, ...Shared.wallpapers];
        maker.running = true;
    }

    Component.onCompleted: look()
    Connections {
        target: Shared
        function onWallpapersChanged(): void { root.look(); }
        function onOpenChanged(): void { Shared.open === "launcher" ? opened.restart() : opened.stop(); }
    }
    Timer {
        id: opened
        interval: Spec.thumbsWait
        onTriggered: root.look()
    }
    Tied {
        id: maker
        stdout: SplitParser {
            onRead: line => {
                const at = line.indexOf(" /");
                const copy = line.slice(0, at), picture = line.slice(at + 1);
                if (root.small[picture] !== copy)
                    root.small = Object.assign({}, root.small, { [picture]: copy });
            }
        }
        onExited: {
            root.idle = true;
            if (root.again) {
                root.again = false;
                root.look();
            }
        }
    }
}
