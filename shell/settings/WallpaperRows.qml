import QtQuick
import Quickshell.Widgets
import qs
import qs.kit
import qs.launcher as Launcher
import qs.settings

// Every image in the folder. One click puts it in the banner, and saving on the screens.
Cards {
    id: root

    readonly property var pictures: Shared.wallpapers

    Card {
        at: "top"
        visible: root.pictures.length === 0

        SettingRow {
            title: "No images yet"
            text: "Put a PNG or a JPG in the folder below, or pick another folder"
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
                readonly property bool picked: modelData === Draft.wallpaper
                readonly property string file: "file://" + modelData.split("/").map(encodeURIComponent).join("/")

                width: Math.floor((grid.width - (grid.across - 1) * Spec.pictureGap) / grid.across)
                height: Math.round(width * Spec.pictureTall)
                radius: Livery.radiusControlL
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData.split("/").pop()
                Accessible.checked: picked
                onClicked: Draft.pickWallpaper(modelData)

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
