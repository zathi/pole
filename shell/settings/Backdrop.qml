import QtQuick
import qs.settings

// The wallpaper you picked, saved or not, behind a banner.
Image {
    anchors.fill: parent
    source: Draft.wallpaper === "" ? "" : "file://" + Draft.wallpaper.split("/").map(encodeURIComponent).join("/")
    sourceSize.width: width * Screen.devicePixelRatio
    fillMode: Image.PreserveAspectCrop
    autoTransform: true
    asynchronous: true
    retainWhileLoading: true
}
