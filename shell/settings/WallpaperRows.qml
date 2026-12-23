import QtQuick
import Quickshell.Widgets
import qs
import qs.kit
import qs.launcher as Launcher
import qs.settings

// Every image in the folder. One click puts it in the banner, and saving on the screens.
Column {
    id: root

    readonly property var pictures: Shared.wallpapers
    readonly property int across: Math.max(2, Math.floor((width + Spec.pictureGap) / (Spec.pictureLeast + Spec.pictureGap)))

    spacing: Spec.labelGap

    SmallLabel {
        text: root.pictures.length === 1 ? "1 image" : `${root.pictures.length} images`
        visible: root.pictures.length > 0
    }
    Group {
        width: parent.width
        visible: root.pictures.length === 0

        SettingRow {
            title: "No images yet"
            text: "Put a PNG or a JPG in the folder below, or pick another folder"
        }
    }
    Grid {
        width: parent.width
        columns: root.across
        spacing: Spec.pictureGap

        Repeater {
            model: root.pictures

            Control {
                id: tile

                required property string modelData
                readonly property bool picked: modelData === Draft.wallpaper
                readonly property string file: "file://" + modelData.split("/").map(encodeURIComponent).join("/")

                width: Math.floor((root.width - (root.across - 1) * Spec.pictureGap) / root.across)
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
