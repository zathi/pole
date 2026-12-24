import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.services
import qs.settings

// What the others see, one of each kind, as you set it.
Hero {
    id: root

    readonly property var watchers: [...Casts.list.filter(c => c.live).map(c => c.app || "An app"),
        ...(Shared.recording > 0 ? ["Pole's recording"] : [])]
    readonly property string mode: Draft.view.privacyMode
    readonly property var kinds: [
        { kind: "notifications", from: "Messages", shown: "Dinner at eight?", hidden: "New notification" },
        { kind: "clipboard", from: "Clipboard", shown: "The last words you copied", hidden: "Copied text" },
        { kind: "calendar", from: "Calendar", shown: "Dentist, 14:00", hidden: "An event, 14:00" },
        { kind: "networks", from: "Network", shown: "home-5g", hidden: "Connected" },
        { kind: "music", from: "Music", shown: "The song and who plays it", hidden: "Music" },
        { kind: "recents", from: "Launcher", shown: "Mail, notes, photos", hidden: "No recent apps" }
    ]

    caption: [{ off: "Others see all of it", sharing: "What others see while you share", on: "What Pole shows, also to you" }[mode],
        watchers.length > 0 ? `${[...new Set(watchers)].join(", ")} can see the screen` : Casts.available ? "nobody is watching now" : Casts.why].join(" · ")
    buttons: [
        Button {
            text: Config.now.privacyMode === "on" ? "Stop hiding" : "Hide now"
            onClicked: Config.set("privacyMode", Config.now.privacyMode === "on" ? "sharing" : "on")
        }
    ]

    Grid {
        id: grid

        readonly property int rows: root.kinds.length / columns
        readonly property real tall: (root.tall - 2 * Spec.heroPadding - (rows - 1) * rowSpacing) / rows

        x: Spec.heroPadding
        y: Spec.heroPadding
        columns: root.upright ? 2 : 3
        rowSpacing: Spec.margin
        columnSpacing: Spec.margin

        Repeater {
            model: root.kinds

            Rectangle {
                id: tile

                required property var modelData
                readonly property bool hides: root.mode !== "off" && Draft.view.hides.includes(modelData.kind)

                width: (root.width - 2 * Spec.heroPadding - (grid.columns - 1) * grid.columnSpacing) / grid.columns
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
                        font.pixelSize: Kit.Spec.monoField * grow
                        font.letterSpacing: 0
                        color: Livery.textTertiary
                        text: tile.modelData.from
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
