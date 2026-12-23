import QtQuick
import Quickshell
import qs
import qs.kit
import qs.settings

// The three layouts of the panel, drawn, and how it opens.
Cards {
    Picker {
        id: picker

        lying: width < PanelSpec.lying ? PanelSpec.thumbWide : 0
        tall: lying > 0 ? PanelSpec.thumbLying : PanelSpec.thumb
        name: "panelLayout"
        model: ["mosaic", "wide", "today"].map(value => ({ value, title: Pages.shown("panelLayout", value),
            text: { mosaic: "Equal squares, each button in its own", wide: "The cover across the top, time on it", today: "Your day in the middle" }[value] }))

        picture: Rectangle {
            id: small

            property var entry: ({ value: "mosaic" })
            color: Ink.shell.bgGround

            SystemClock {
                id: now
                precision: SystemClock.Minutes
            }
            PanelSketch {
                anchors.centerIn: parent
                layout: small.entry.value
                date: now.date
                clock: Draft.view.clock
                k: Math.min((small.width - 2 * PanelSpec.thumbIn) / PanelSpec.wide, (small.height - 2 * PanelSpec.thumbIn) / PanelSpec.high)
            }
        }
    }
    Card {
        at: "bottom"

        SettingRow {
            title: "Open and close"
            text: "Press it and let go"
            Keycap { text: "Mod" }
        }
        SettingRow {
            title: "Search"
            text: "Or just start typing with the panel open"
            Row {
                spacing: Livery.spaceChip
                Keycap { text: "Mod" }
                Keycap { text: "Space" }
            }
        }
    }
}
