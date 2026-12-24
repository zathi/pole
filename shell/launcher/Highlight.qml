import QtQuick
import qs.kit
import qs.launcher

// The one mark under the selected item. It stretches from where it is to where that item
// is going, and is simply there on a fresh opening.
Stretch {
    id: root

    property var place: null // { x, y, width, height, radius }, or null
    property bool gliding: false
    property bool there: false // it has a place to go from

    function follow(): void {
        if (place) {
            const to = Qt.rect(place.x, place.y, place.width, place.height);
            if (there && gliding)
                go(to, place.radius);
            else
                put(to, place.radius);
        }
        there = place !== null;
    }
    onPlaceChanged: follow()
    Component.onCompleted: follow()

    visible: place !== null
}
