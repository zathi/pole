import QtQuick
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// A notification as it shows right now: with its words, or without them.
Hero {
    id: root

    readonly property var watchers: [...Casts.list.filter(c => c.live).map(c => c.app || "an app"),
        ...(Shared.recording > 0 ? ["pole's recording"] : [])]

    title: "privacy"
    rise: Spec.heroRiseCard
    caption: (watchers.length > 0 ? `${[...new Set(watchers)].join(", ")} can see the screen` : Casts.available ? "nobody is watching the screen" : Casts.why)
        + (Privacy.on ? " · hiding now" : "")
    buttons: [
        Button {
            text: Config.now.privacyMode === "on" ? "stop hiding" : "hide now"
            onClicked: Config.set("privacyMode", Config.now.privacyMode === "on" ? "sharing" : "on")
        }
    ]

    Card {
        from: "messages"
        text: Privacy.hides("notifications") ? "new notification" : "dinner at eight?"
        rest: root.rest
    }
}
