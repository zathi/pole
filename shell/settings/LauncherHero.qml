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
    readonly property var rows: copies ? [["", "clipboard", "The last words you copied"], ["", "clipboard", "A link you copied before"], ["", "clipboard", "A color, #a86bff"]]
        : ["appsOrder", "hiddenApps"].includes(Draft.touched) ? apps.slice(0, 4).map(a => [a.icon, "window", a.name, "App"])
        : [...apps.slice(0, 1).map(a => [a.icon, "window", a.name, "App"]),
            ...[["windows", "window", "Report, page 2", "Window"], ["files", "file", "report.pdf", "File"], ["settings", "volume", "Volume", "Switch"]]
                .filter(r => !view.searchOff.includes(r[0])).map(r => ["", r[1], r[2], r[3]])]

    pictured: true
    caption: copies ? [view.clipboardEnter === "paste" ? "Enter pastes" : "Enter only copies", `keeps ${view.copiesKept}`,
            { 0: "until you log out", 1: "for an hour", 24: "for a day", "-1": "until you clear them" }[view.copiesFor]].join(" · ")
        : Pages.finds(view)

    back: Backdrop {}

    readonly property bool grown: copies ? view.island : Draft.grows(QsWindow.window?.screen?.name ?? "") // black, like the island
    readonly property bool tiled: view.launcherLook === "tiles"

    front: [
        LauncherTiles {
            anchors.horizontalCenter: parent?.horizontalCenter
            y: Spec.heroPadding
            width: root.width - 2 * Spec.heroPadding
            height: root.tall - 2 * y
            visible: root.tiled
            upright: root.upright
            glyph: root.copies ? "clipboard" : "search"
            hint: root.copies ? "Search clipboard" : "Apps, files, settings, actions"
            name: "Recent"
            rows: root.rows
        },
        Rectangle {
            anchors.horizontalCenter: parent?.horizontalCenter
            y: Spec.heroPadding
            visible: !root.tiled
            width: Math.min(Launcher.Spec.width, root.width - 2 * Spec.heroPadding)
            height: root.tall - 2 * y
            radius: Launcher.Spec.radius
            color: root.grown ? Ink.shell.bgFloat : "transparent"

            Lit {
                anchors.fill: parent
                look: Ink.shell
                radius: parent.radius
                visible: !root.grown
            }

            Column {
                anchors.fill: parent
                clip: true // not the line of the ground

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
                    words: root.copies ? "Search clipboard" : "Apps, files, settings, actions"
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
    ]
}
