pragma Singleton

import QtQuick
import Quickshell
import qs

// The island is black in every theme, so in the light one it keeps the dark
// colours. The others change it as they change everything.
Singleton {
    readonly property var palette: Livery.theme === "light" ? Livery.palettes.dark : Livery.palette

    readonly property color ground: palette["bg.float"]
    readonly property color hairline: palette["line.hairline"]
    readonly property color unlit: palette["line.default"]
    readonly property color text: palette["text.primary"]
    readonly property color quiet: palette["text.tertiary"]
    readonly property color off: palette["text.disabled"]
    readonly property color ask: palette["signal.ask"]
    readonly property color critical: palette["signal.critical"]
}
