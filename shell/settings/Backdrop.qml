import QtQuick
import qs

// The wallpaper on the screen, behind a banner.
Image {
    anchors.fill: parent
    source: Shared.wallpaper === "" ? "" : "file://" + Shared.wallpaper.split("/").map(encodeURIComponent).join("/")
    sourceSize.width: width * Screen.devicePixelRatio
    fillMode: Image.PreserveAspectCrop
    autoTransform: true
    asynchronous: true
    retainWhileLoading: true
}
