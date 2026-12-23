import QtQuick
import qs.config
import qs.settings

// The themes, as they look on your wallpaper.
Cards {
    ThemePicker {}
    Card {
        at: "right"

        Setting { name: "themeByDay" }
        Hours {
            title: "The hours of the day"
            text: `Then ${Pages.shown("theme", Draft.base.theme)}`
            visible: Draft.base.themeByDay
            from: "dayFrom"
            to: "dayTo"
            starts: "Light"
            ends: Pages.shown("theme", Draft.base.theme)
        }
    }
}
