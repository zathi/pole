import QtQuick
import qs
import qs.launcher

// The one mark under the selected item. It slides when you move, each step from
// where it is, and is simply there when what is listed changes.
Rectangle {
    id: root

    property Item target
    property Item within // what x and y are in
    property bool gliding: false
    readonly property rect place: {
        let x = 0, y = 0;
        for (let item = target; item && item !== within; item = item.parent) {
            x += item.x;
            y += item.y;
        }
        return Qt.rect(x, y, target?.width ?? 0, target?.height ?? 0);
    }

    // while the rows are made again it stays where it was
    function follow(): void {
        if (!target || place.height === 0)
            return;
        x = place.x;
        y = place.y;
        width = place.width;
        height = place.height;
        radius = target.radius;
    }
    onPlaceChanged: follow()
    onTargetChanged: follow()

    color: Livery.bgHover

    Behavior on x { enabled: root.gliding; Glide {} }
    Behavior on y { enabled: root.gliding; Glide {} }
    Behavior on width { enabled: root.gliding; Glide {} }
    Behavior on height { enabled: root.gliding; Glide {} }
    Behavior on radius { enabled: root.gliding; Glide {} }
}
