import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.greeter

// How the selected account's desktop looks, from what its Pole left for the login.
// Someone else wrote it, so only what makes sense is taken.
Scope {
    id: root

    required property string user
    readonly property string folder: `${Options.looks}/${user}`

    function take(text: string): void {
        let look = {};
        try {
            look = JSON.parse(text) ?? {};
        } catch (error) {}
        Livery.theme = Livery.themes.includes(look.theme) ? look.theme : "dark";
        const fits = ["width", "height", "radius", "top", "ear"].every(key => look.island?.[key] >= 0 && look.island[key] <= 400);
        Shared.resting = fits ? look.island : {};
    }

    FileView {
        id: file
        path: root.user === "" ? "" : root.folder + "/look.json"
        blockLoading: true
        printErrors: false
        onLoaded: root.take(text())
        onLoadFailed: root.take("{}")
    }
    FileView { // only to know whether it is there
        path: root.user === "" ? "" : root.folder + "/wallpaper.png"
        blockLoading: true
        printErrors: false
        onLoaded: Shared.wallpaper = path
        onLoadFailed: Shared.wallpaper = ""
    }
}
