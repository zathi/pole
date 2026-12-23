import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.kit
import qs.launcher as Launcher
import qs.settings

// Every image in the folder. One click puts it in the banner, and saving on the screens.
Cards {
    id: root

    readonly property var pictures: Shared.wallpapers
    readonly property var places: ["", ...Quickshell.screens.map(s => s.name)]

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
        visible: root.places.length > 2

        SettingRow {
            title: "Which screen"
            text: Pages.wall === "" ? "Every one without an image of its own" : Draft.own(Pages.wall) === "" ? "The same as the others until you pick one" : "It has an image of its own"

            Button {
                text: "Same as the others"
                visible: Pages.wall !== "" && Draft.own(Pages.wall) !== ""
                onClicked: Draft.pickWallpaper(Pages.wall, "")
            }
            Segmented {
                model: ["Every screen", ...root.places.slice(1)]
                current: Math.max(0, root.places.indexOf(Pages.wall))
                Accessible.name: "Which screen"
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
