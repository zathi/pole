import QtQuick
import qs
import qs.launcher

// The one mark under the selected item. It slides from where it is to where that item
// is going, and is simply there on a fresh opening.
Rectangle {
    id: root

    property var place: null // { x, y, width, height, radius }, or null
    property bool gliding: false
    property bool moving: false

    function follow(): void {
        if (!place) {
            moving = false;
            return;
        }
        x = place.x;
        y = place.y;
        width = place.width;
        height = place.height;
        radius = place.radius;
        moving = gliding;
    }
    onPlaceChanged: follow()
    onGlidingChanged: moving = gliding && place !== null
    Component.onCompleted: follow()

    color: Livery.bgHover
    visible: place !== null

    Behavior on x { enabled: root.moving; Glide {} }
    Behavior on y { enabled: root.moving; Glide {} }
    Behavior on width { enabled: root.moving; Glide {} }
    Behavior on height { enabled: root.moving; Glide {} }
    Behavior on radius { enabled: root.moving; Glide {} }
}
