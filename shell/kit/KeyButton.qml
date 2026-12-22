import QtQuick
import qs

// A keycap you can also click, such as Esc on a drawer.
Control {
    id: root

    property alias text: cap.text

    implicitWidth: cap.implicitWidth
    implicitHeight: cap.implicitHeight
    radius: Livery.radiusKey

    Keycap {
        id: cap
        hovered: root.hovered
        down: root.held
    }
}
