pragma Singleton

import Quickshell
import qs.services

// What the launcher can do besides opening things. hold: it cannot be undone, so
// it takes the hold to confirm.
Singleton {
    readonly property var all: [
        { key: "overview", text: "overview", words: "windows workspaces", icon: "window", there: Niri.available,
            run: () => Niri.toggleOverview() },
        ...Power.profiles.map(name => ({
            key: name, text: name, words: "power profile", icon: "powerProfile", there: true,
            where: name === Power.profile ? "power profile · in use" : "power profile",
            run: () => Power.setProfile(name)
        })),
        { key: "screens off", text: "turn the screens off", words: "monitor display", icon: "display", there: Niri.available,
            run: () => Niri.act({ PowerOffMonitors: {} }) },
        { key: "sleep", text: "sleep", words: "suspend", icon: "nightLight", there: true,
            run: () => Quickshell.execDetached(["systemctl", "suspend"]) },
        { key: "log out", text: "log out", words: "quit exit leave", icon: "user", there: Niri.available, hold: true,
            run: () => Niri.act({ Quit: { skip_confirmation: true } }) },
        { key: "restart", text: "restart", words: "reboot", icon: "power", there: true, hold: true,
            run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
        { key: "shut down", text: "shut down", words: "power off", icon: "power", there: true, hold: true,
            run: () => Quickshell.execDetached(["systemctl", "poweroff"]) }
    ].filter(a => a.there)
}
