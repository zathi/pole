import QtQuick
import qs.settings

// The wallpaper you picked, saved or not, behind a banner.
Image {
    property string screen // one with an image of its own shows that
    readonly property string path: Draft.wallpaperOn(screen)

    anchors.fill: parent
    source: path === "" ? "" : "file://" + path.split("/").map(encodeURIComponent).join("/")
    // upright, it is as tall as the banner and cut at the sides
    sourceSize.width: Math.max(width, height * Screen.width / Math.max(1, Screen.height)) * Screen.devicePixelRatio
    fillMode: Image.PreserveAspectCrop
    autoTransform: true
    asynchronous: true
    retainWhileLoading: true
}
