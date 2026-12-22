import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.lock as Lock
import qs.greeter

// Runs in the desktop, not in the login: leaves a small copy of the wallpaper and the
// island's shape where the login can read them. Without the folder, which only the
// login's module makes, there is no login of Pole's and nothing is written.
Scope {
    id: root

    readonly property var look: ({ theme: Livery.theme, island: Shared.resting })
    readonly property string wallpaper: Shared.wallpaper
    onLookChanged: soon.restart()
    onWallpaperChanged: soon.restart()

    Timer {
        id: soon
        interval: 1000 // several changes in a row are one
        onTriggered: {
            if (copy.running)
                restart();
            else
                copy.running = true;
        }
    }
    Process {
        id: copy
        command: ["bash", Quickshell.shellPath("greeter/share.sh"), `${Options.looks}/${Quickshell.env("USER")}`,
            Lock.Spec.picture, JSON.stringify(root.look), root.wallpaper]
    }
}
