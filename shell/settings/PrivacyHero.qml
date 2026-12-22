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

    shaded: false
    caption: (watchers.length > 0 ? `${[...new Set(watchers)].join(", ")} can see the screen` : Casts.available ? "nobody is watching the screen" : Casts.why)
        + (Privacy.on ? " · hiding now" : "")
    buttons: [
        Button {
            text: Config.now.privacyMode === "on" ? "stop hiding" : "hide now"
            onClicked: Config.set("privacyMode", Config.now.privacyMode === "on" ? "sharing" : "on")
        }
    ]

    Rectangle {
        anchors.centerIn: parent
        width: Spec.openWidth
        height: Spec.openHeight
        radius: Spec.openRadius
        color: Dark.bgFloat
        border.width: Spec.line
        border.color: Dark.lineDefault

        Column {
            anchors.verticalCenter: parent.verticalCenter
            x: Spec.openPadding
            width: parent.width - 2 * x
            spacing: Livery.spaceChip

            Label {
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Dark.textTertiary
                text: "messages"
            }
            Label {
                type: Livery.typeTitlePointer
                color: Dark.textPrimary
                text: Privacy.hides("notifications") ? "new notification" : "dinner at eight?"
            }
        }
    }
}
