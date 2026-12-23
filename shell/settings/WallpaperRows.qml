import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.kit
import qs.launcher as Launcher
import qs.settings
import qs.wallpaper

// Every image in the folder. One click puts it in the banner, and saving on the screens.
Cards {
    id: root

    readonly property var pictures: Shared.wallpapers
    // the lock is one more place; the screens only when there are several, or one kept its own
    readonly property bool several: Quickshell.screens.length > 1 || Quickshell.screens.some(s => s.name in Library.screens)
    readonly property var places: ["", ...(several ? Quickshell.screens.map(s => s.name) : []), Library.lock]
    readonly property bool locks: Pages.wall === Library.lock

    Card {
        at: "top"
        visible: root.pictures.length === 0

        SettingRow {
            title: "No images yet"
            text: "Put a PNG or a JPG in the folder below, or pick another folder"
        }
    }
    Card {
        at: "top"
        SettingRow {
            title: "Where"
            text: root.locks && Draft.own(Pages.wall) === "" ? "The one of the screens, out of focus, until you pick one"
                : root.locks ? "It has an image of its own, out of focus" : Pages.wall === "" ? root.several ? "Every one without an image of its own" : "Behind the windows" : Draft.own(Pages.wall) === "" ? "The same as the others until you pick one" : "It has an image of its own"

            Button {
                text: root.locks ? "Same as the screens" : "Same as the others"
                visible: Pages.wall !== "" && Draft.own(Pages.wall) !== ""
                onClicked: Draft.pickWallpaper(Pages.wall, "")
            }
            Segmented {
                model: [root.several ? "Every screen" : "The screen", ...root.places.slice(1, -1), "Lock screen"]
                current: Math.max(0, root.places.indexOf(Pages.wall))
                Accessible.name: "Where"
                onChosen: i => Pages.wall = root.places[i]
            }
        }
    }
    Grid {
        id: grid

        property string at: "top"
        readonly property int across: Math.max(2, Math.floor((width + Spec.pictureGap) / (Spec.pictureLeast + Spec.pictureGap)))

        width: parent?.width ?? 0
        columns: across
        visible: root.pictures.length > 0
        spacing: Spec.pictureGap

        Repeater {
            model: root.pictures

            Control {
                id: tile

                required property string modelData
                readonly property bool picked: modelData === Draft.wallpaperOn(Pages.wall)
                readonly property string file: "file://" + modelData.split("/").map(encodeURIComponent).join("/")

                width: Math.floor((grid.width - (grid.across - 1) * Spec.pictureGap) / grid.across)
                height: Math.round(width * Spec.pictureTall)
                radius: Livery.radiusControlL
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData.split("/").pop()
                Accessible.checked: picked
                onClicked: Draft.pickWallpaper(Pages.wall, modelData)

                ClippingRectangle {
                    anchors.fill: parent
                    radius: tile.radius
                    color: Livery.bgGroup

                    component Picture: Image {
                        anchors.fill: parent
                        fillMode: Image.PreserveAspectCrop
                        autoTransform: true
                        asynchronous: true
                    }
                    // the small copy is there at once; the sharp one takes its place
                    Picture { source: Launcher.Thumbs.of(tile.modelData) }
                    Picture {
                        source: tile.file
                        sourceSize.width: tile.width * Screen.devicePixelRatio
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: tile.radius
                    color: "transparent"
                    border.width: tile.picked ? Spec.pickLine : Spec.line
                    border.color: tile.picked ? Livery.signalSelect : tile.hovered ? Livery.textTertiary : Livery.lineDefault
                }
            }
        }
    }
}
