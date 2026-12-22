import QtQuick
import qs

// A list or page that scrolls. Both ends share the kerb, along the direction it
// scrolls.
Flickable {
    id: root

    contentWidth: width
    clip: true
    boundsBehavior: Flickable.DragOverBounds
    boundsMovement: Flickable.StopAtBounds
    interactive: contentHeight > height

    // keep something inside in view
    function show(item: Item): void {
        const y = item.mapToItem(contentItem, 0, 0).y;
        if (y < contentY)
            contentY = Math.max(0, y);
        else if (y + item.height > contentY + height)
            contentY = Math.min(contentHeight - height, y + item.height - height);
    }

    onVerticalOvershootChanged: {
        const kerb = verticalOvershoot < 0 ? top : bottom;
        if (dragging && verticalOvershoot !== 0)
            kerb.push(Math.abs(verticalOvershoot));
    }
    onDraggingChanged: if (!dragging) { top.release(); bottom.release(); }

    WheelHandler {
        blocking: false
        enabled: root.interactive
        onWheel: event => {
            const by = event.pixelDelta.y || event.angleDelta.y;
            const kerb = by > 0 && root.atYBeginning ? top : by < 0 && root.atYEnd ? bottom : null;
            if (!kerb)
                return;
            kerb.step();
            settle.restart();
        }
    }
    Timer {
        id: settle
        interval: Spec.kerbWheelHold
        onTriggered: { top.release(); bottom.release(); }
    }

    Kerb {
        id: top
        parent: root
        z: 1
        x: (root.width - width) / 2
        y: (width - height) / 2
        rotation: 90
    }
    Kerb {
        id: bottom
        parent: root
        z: 1
        x: (root.width - width) / 2
        y: root.height - (width + height) / 2
        rotation: -90
    }
}
