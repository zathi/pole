import QtQuick
import qs
import qs.kit

// A part of something drawn small, in its place [x, y, width, height] or on its way
// to a new one. What has no place there melts away.
Rectangle {
    id: root

    property var at: [0, 0, 0, 0]
    property bool there: true
    property bool moves: false

    x: at[0]
    y: at[1]
    width: at[2] ?? 0
    height: at[3] ?? 0
    opacity: there ? 1 : 0
    visible: opacity > 0
    Behavior on x { enabled: root.moves; Morph {} }
    Behavior on y { enabled: root.moves; Morph {} }
    Behavior on width { enabled: root.moves; Morph {} }
    Behavior on height { enabled: root.moves; Morph {} }
    Behavior on opacity { enabled: root.moves; NumberAnimation { duration: Motion.fade } }
}
