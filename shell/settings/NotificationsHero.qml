import QtQuick
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The size a notification takes, with its words. Try sends a real one.
Hero {
    id: root

    title: "notifications"
    rise: Spec.heroRiseCard
    caption: Notifications.available ? `stays ${Pages.say("closeAfter", Config.now.closeAfter)}` : Notifications.why
    buttons: [
        Button {
            text: "try a notification"
            enabled: Notifications.available && !note.running
            onClicked: note.running = true
        }
    ]

    TryNote { id: note }

    Card {
        from: "pole"
        text: note.text
        rest: root.rest
    }
}
