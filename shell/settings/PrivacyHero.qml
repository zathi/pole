import QtQuick
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// What the others see, one of each kind, as you set it.
Hero {
    id: root

    readonly property var watchers: [...Casts.list.filter(c => c.live).map(c => c.app || "an app"),
        ...(Shared.recording > 0 ? ["pole's recording"] : [])]
    readonly property string mode: Draft.view.privacyMode
    readonly property var kinds: [
        { kind: "notifications", from: "messages", shown: "dinner at eight?", hidden: "new notification" },
        { kind: "clipboard", from: "clipboard", shown: "the last words you copied", hidden: "copied text" },
        { kind: "calendar", from: "calendar", shown: "dentist, 14:00", hidden: "an event, 14:00" },
        { kind: "networks", from: "network", shown: "home-5g", hidden: "connected" },
        { kind: "music", from: "music", shown: "the song and who plays it", hidden: "music" },
        { kind: "recents", from: "launcher", shown: "mail, notes, photos", hidden: "no recent apps" }
    ]

    caption: [{ off: "others see all of it", sharing: "what others see while you share", on: "what pole shows, also to you" }[mode],
        watchers.length > 0 ? `${[...new Set(watchers)].join(", ")} can see the screen` : Casts.available ? "nobody is watching now" : Casts.why].join(" · ")
    buttons: [
        Button {
            text: Config.now.privacyMode === "on" ? "stop hiding" : "hide now"
            onClicked: Config.set("privacyMode", Config.now.privacyMode === "on" ? "sharing" : "on")
        }
    ]

    Grid {
        id: grid

        readonly property real tall: (root.height - Spec.heroPadding - 2 * Spec.heroBottom - Livery.sizeHeightDefault - rowSpacing) / 2

        x: Spec.heroPadding
        y: Spec.heroPadding
        columns: 3
        rowSpacing: Spec.labelGap
        columnSpacing: Spec.labelGap

        Repeater {
            model: root.kinds

            Rectangle {
                id: tile

                required property var modelData
                readonly property bool hides: root.mode !== "off" && Draft.view.hides.includes(modelData.kind)

                width: (root.width - 2 * Spec.heroPadding - 2 * grid.columnSpacing) / 3
                height: grid.tall
                radius: Livery.radiusControlL
                color: Livery.bgFloat
                border.width: Spec.line
                border.color: Livery.lineDefault

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    x: Livery.spacePanel
                    width: parent.width - 2 * x
                    spacing: Livery.spaceChip

                    Label {
                        type: Livery.typeLabelPointer
                        font.letterSpacing: 0
                        color: Livery.textTertiary
                        text: tile.modelData.from
                        visible: root.shrink < Spec.heroMiddle
                    }
                    Label {
                        width: parent.width
                        elide: Text.ElideRight
                        type: Livery.typeTitlePointer
                        color: tile.hides ? Livery.textTertiary : Livery.textPrimary
                        text: tile.hides ? tile.modelData.hidden : tile.modelData.shown
                    }
                }
            }
        }
    }
}
