import QtQuick
import qs
import qs.kit
import qs.config
import qs.settings

// The wallpaper on the screen, and the ones beside it in the folder.
Hero {
    id: root

    readonly property var all: Shared.wallpapers
    readonly property int at: all.indexOf(Shared.wallpaper)

    function turn(by: int): void {
        Shared.setWallpaper(all[(at + by + all.length) % all.length]);
    }

    shaded: all.length > 0
    caption: at < 0 ? "" : `${Shared.wallpaper.split("/").pop()} · ${at + 1} of ${all.length}`
    buttons: [
        Button { icon: "previous"; tip: "previous wallpaper"; visible: root.all.length > 1; onClicked: root.turn(-1) },
        Button { icon: "next"; tip: "next wallpaper"; visible: root.all.length > 1; onClicked: root.turn(1) }
    ]

    Image {
        anchors.fill: parent
        source: Shared.wallpaper === "" ? "" : "file://" + Shared.wallpaper.split("/").map(encodeURIComponent).join("/")
        sourceSize.width: width * Screen.devicePixelRatio
        fillMode: Image.PreserveAspectCrop
        autoTransform: true
        asynchronous: true
        retainWhileLoading: true
    }
    Label {
        anchors.centerIn: parent
        color: Dark.textTertiary
        text: `no images in ${Pages.say("wallpaperFolder", Config.now.wallpaperFolder)}`
        visible: root.all.length === 0
    }
}
