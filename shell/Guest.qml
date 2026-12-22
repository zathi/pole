import QtQuick

// Something that borrows the island: Shared.lend(guest), then Shared.takeBack(guest).
// The island grows to this size, then shows the content.
QtObject {
    property string name
    property real width
    property real height
    property real radius
    property Component content
    property string flag // the rim: "ask", "critical" or ""
    property bool keyboard: true // it takes the keys from the first frame
    property real dims: 0 // how dark the desktop behind gets, 0 to 1
    property bool holds: false // a click outside does not dismiss it

    signal dismissed // Esc on the island, or a click outside: the owner decides
}
