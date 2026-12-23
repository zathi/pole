pragma Singleton

import Quickshell
import qs
import qs.services
import qs.launcher

// What the launcher can do besides opening things. hold: it cannot be undone, so
// it takes the hold to confirm.
Singleton {
    // round and round, in the order of their names
    function turnWallpaper(by: int): void {
        const all = Search.images, at = all.indexOf(Shared.wallpaper);
        Shared.setWallpaper(all[at < 0 ? (by > 0 ? 0 : all.length - 1) : (at + by + all.length) % all.length]);
    }

    readonly property var all: [
        { key: "overview", text: "Overview", words: "windows workspaces", icon: "window", there: Niri.available,
            run: () => Niri.toggleOverview() },
        ...Power.profiles.map(name => ({
            key: name, text: Power.title(name), words: "power profile", icon: "powerProfile", there: true,
            where: name === Power.profile ? "Power profile · in use" : "Power profile",
            run: () => Power.setProfile(name)
        })),
        { key: "next wallpaper", text: "Next wallpaper", words: "wallpaper background", icon: "image", there: Search.images.length > 1,
            run: () => turnWallpaper(1) },
        { key: "previous wallpaper", text: "Previous wallpaper", words: "wallpaper background", icon: "image", there: Search.images.length > 1,
            run: () => turnWallpaper(-1) },
        { key: "screens off", text: "Turn the screens off", words: "monitor display", icon: "display", there: Niri.available,
            run: () => Niri.act({ PowerOffMonitors: {} }) },
        { key: "sleep", text: "Sleep", words: "suspend", icon: "nightLight", there: true,
            run: () => Quickshell.execDetached(["systemctl", "suspend"]) },
        { key: "log out", text: "Log out", words: "quit exit leave", icon: "user", there: Niri.available, hold: true,
            run: () => Niri.act({ Quit: { skip_confirmation: true } }) },
        { key: "restart", text: "Restart", words: "reboot", icon: "power", there: true, hold: true,
            run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
        { key: "shut down", text: "Shut down", words: "power off", icon: "power", there: true, hold: true,
            run: () => Quickshell.execDetached(["systemctl", "poweroff"]) }
    ].filter(a => a.there)
}
