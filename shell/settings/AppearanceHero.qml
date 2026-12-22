import QtQuick
import qs
import qs.kit
import qs.config
import qs.settings

// The wallpaper on the screen with the island on it, the ones beside it in the folder, and a window in
// the theme you picked.
Hero {
    id: root

    readonly property var all: Shared.wallpapers
    readonly property int at: all.indexOf(Shared.wallpaper)

    function turn(by: int): void {
        Shared.setWallpaper(all[(at + by + all.length) % all.length]);
    }

    title: "appearance"
    pictured: Shared.wallpaper !== ""
    caption: all.length === 0 ? `no images in ${Pages.say("wallpaperFolder", Config.now.wallpaperFolder)}`
        : at < 0 ? "" : `${Shared.wallpaper.split("/").pop()} · ${at + 1} of ${all.length}`
    buttons: [
        Button { icon: "previous"; tip: "previous wallpaper"; visible: root.all.length > 1; onClicked: root.turn(-1) },
        Button { icon: "next"; tip: "next wallpaper"; visible: root.all.length > 1; onClicked: root.turn(1) }
    ]

    Backdrop {}
    Sketch { anchors.horizontalCenter: parent.horizontalCenter }

    front: Surface {
        anchors.right: parent?.right
        anchors.rightMargin: Spec.sampleRight
        y: Spec.sampleTop
        width: Spec.sampleWidth
        height: Spec.sampleHeight
        radius: Livery.radiusControlL
        color: Livery.bgGround
        opacity: root.rest
        visible: opacity > 0 && root.width >= Spec.sampleRoom
        Accessible.role: Accessible.StaticText
        Accessible.name: `a window in ${words.text}`

        Column {
            x: Livery.spaceControls
            y: Livery.spaceControls
            width: parent.width - 2 * x
            spacing: Livery.spaceIconLabel

            Label {
                id: words
                type: Livery.typeCaptionPointer
                color: Livery.textPrimary
                text: Pages.say("theme", Config.now.theme)
            }
            Repeater {
                model: Spec.sampleLines

                Rectangle {
                    required property real modelData
                    width: parent.width * modelData
                    height: Spec.sampleLine
                    radius: height / 2
                    color: Livery.textDisabled
                }
            }
            Rectangle {
                width: parent.width * Spec.sampleButton
                height: Spec.sampleButtonHeight
                radius: Livery.radiusKey
                color: Livery.buttonPrimaryBg
            }
        }
    }
}
