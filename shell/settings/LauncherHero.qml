import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher as Launcher
import qs.settings

// The launcher, drawn as your choices make it, or the clipboard when you change that.
Hero {
    id: root

    readonly property var view: Draft.view
    readonly property bool copies: ["clipboardEnter", "copiesKept", "copiesFor"].includes(Draft.touched)
    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay && !view.hiddenApps.includes(a.id))
        .sort((a, b) => (view.appsOrder === "name" ? 0 : Launcher.Memory.count("app:" + b.id) - Launcher.Memory.count("app:" + a.id)) || a.name.localeCompare(b.name))
    readonly property var rows: copies ? [["", "clipboard", "the last words you copied"], ["", "clipboard", "a link you copied before"], ["", "clipboard", "a color, #a86bff"]]
        : ["appsOrder", "hiddenApps"].includes(Draft.touched) ? apps.slice(0, 4).map(a => [a.icon, "window", a.name, "app"])
        : [...apps.slice(0, 1).map(a => [a.icon, "window", a.name, "app"]),
            ...[["windows", "window", "report, page 2", "window"], ["files", "file", "report.pdf", "file"], ["settings", "volume", "volume", "switch"]]
                .filter(r => !view.searchOff.includes(r[0])).map(r => ["", r[1], r[2], r[3]])]

    pictured: true
    caption: copies ? [view.clipboardEnter === "paste" ? "enter pastes" : "enter only copies", `keeps ${view.copiesKept}`,
            { 0: "until you log out", 1: "for an hour", 24: "for a day" }[view.copiesFor]].join(" · ")
        : [view.appsOrder === "name" ? "by name" : "most used first", view.searchOff.includes("calculator") ? "" : "= calculates",
            view.hiddenApps.length > 0 ? `${view.hiddenApps.length} hidden` : ""].filter(t => t !== "").join(" · ")

    back: Backdrop {}

    front: Rectangle {
        anchors.horizontalCenter: parent?.horizontalCenter
        y: Spec.heroPadding
        width: Math.min(Launcher.Spec.width, root.width - 2 * Spec.heroPadding)
        height: root.height - y - 2 * Spec.heroBottom - Livery.sizeHeightDefault
        radius: Launcher.Spec.radius
        color: Ink.shell.bgFloat
        border.width: Spec.line
        border.color: Ink.shell.lineHairline
        clip: true

        Column {
            width: parent.width

            component Line: Item {
                property alias glyph: glyph.name
                property string app
                property alias words: words.text
                property alias kind: kind.text

                width: parent.width
                height: Livery.sizeHeightDefault

                AppPicture {
                    x: Livery.spacePanel
                    anchors.verticalCenter: parent.verticalCenter
                    name: parent.app
                }
                Icon {
                    id: glyph
                    x: Livery.spacePanel
                    anchors.verticalCenter: parent.verticalCenter
                    color: Ink.shell.textTertiary
                    visible: parent.app === ""
                }
                Label {
                    id: words
                    x: glyph.x + glyph.width + Livery.spaceControls
                    anchors.verticalCenter: parent.verticalCenter
                    color: Ink.shell.textPrimary
                }
                Label {
                    id: kind
                    anchors.right: parent.right
                    anchors.rightMargin: Livery.spacePanel
                    anchors.verticalCenter: parent.verticalCenter
                    type: Livery.typeCaptionPointer
                    color: Ink.shell.textTertiary
                }
            }
            component AppPicture: Launcher.AppIcon {
                width: glyphSize.width
                height: width
                visible: name !== ""
                Icon { id: glyphSize; visible: false; name: "window" }
            }
            Line {
                height: Kit.Spec.paletteField
                glyph: root.copies ? "clipboard" : "search"
                words: root.copies ? "search clipboard" : "apps, files, settings, actions"
            }
            Repeater {
                model: root.rows

                Line {
                    required property var modelData
                    app: modelData[0]
                    glyph: modelData[1]
                    words: modelData[2]
                    kind: modelData[3] ?? ""
                }
            }
        }
    }
}
