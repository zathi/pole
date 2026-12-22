import QtQuick
import QtQuick.Effects
import qs
import qs.lock

// The wallpaper out of focus, behind everything on the lock. The ground is always
// there: with no picture, or one that cannot be read, it is all there is.
Rectangle {
    id: root

    required property real k

    color: Dark.bgGround

    Picture {
        id: picture
        anchors.fill: parent
        visible: false
    }
    MultiEffect {
        anchors.fill: parent
        source: picture
        visible: picture.status === Image.Ready || picture.status === Image.Loading
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1
        blurMax: Spec.blur
        blurMultiplier: root.k
    }
    Rectangle {
        anchors.fill: parent
        color: Dark.bgGround
        opacity: Wall.veil
    }
}
