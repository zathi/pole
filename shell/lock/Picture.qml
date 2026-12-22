import QtQuick
import qs.lock

// The wallpaper, no bigger in memory than a blur needs. The same everywhere, so
// that every screen shares the one that Wall loaded ahead.
Image {
    source: Wall.source
    sourceSize: Qt.size(Spec.picture, Spec.picture)
    fillMode: Image.PreserveAspectCrop
    autoTransform: true
    asynchronous: true
    retainWhileLoading: true
}
