import QtQuick
import qs.settings

// The wallpaper you picked, saved or not, behind a banner.
Image {
    property string screen // one with an image of its own shows that
    readonly property string path: Draft.wallpaperOn(screen)

    anchors.fill: parent
    source: path === "" ? "" : "file://" + path.split("/").map(encodeURIComponent).join("/")
    sourceSize.width: width * Screen.devicePixelRatio
    fillMode: Image.PreserveAspectCrop
    autoTransform: true
    asynchronous: true
    retainWhileLoading: true
}
