import Quickshell

// Where a pill feels the pointer, in the window. A region follows the item it is
// given but not what that item sits in, so it is told where the pill is.
Region {
    required property Base pill
    property real k: 1

    x: Math.floor((pill.x + pill.touch.x) * k)
    y: Math.floor(pill.y * k)
    width: Math.ceil(pill.touch.width * k)
    height: pill.visible ? Math.ceil(pill.touch.height * k) : 0
}
