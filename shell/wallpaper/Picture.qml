import QtQuick
import qs.kit

// An image, and how the next one takes its place: at once, or from the left over
// the one before. It waits until the next one is read.
Item {
    id: root

    property string path // "" is none
    property string fit: "fill" // or fit: all of it, with the ground around
    property string change: "instant" // or wipe
    property real density: 1

    property Item front: one
    property Item coming: null // read, but not there yet

    // once more, over nothing
    function play(): void {
        if (coming === null)
            come(front);
    }
    function take(): void {
        wipe.complete();
        const slot = front === one ? two : one;
        coming = slot;
        slot.path = path;
        // one that was there before is ready already, and so is none
        if (coming === slot && slot.done)
            come(slot);
    }
    function come(slot: Item): void {
        const last = slot === one ? two : one;
        coming = null;
        front = slot;
        slot.z = 1;
        last.z = 0;
        if (change === "wipe" && Motion.morph > 0) {
            slot.width = 0;
            wipe.target = slot;
            wipe.last = last;
            wipe.restart();
        } else {
            slot.width = Qt.binding(() => root.width);
            last.path = "";
        }
    }

    onPathChanged: take()
    Component.onCompleted: if (path !== "" && front.path !== path) take()

    Morph {
        id: wipe
        property Item last: null
        property: "width"
        from: 0
        to: root.width
        onFinished: {
            front.width = Qt.binding(() => root.width);
            last.path = "";
        }
    }

    component Slot: Item {
        id: slot

        property string path
        readonly property bool done: path === "" || image.status === Image.Ready || image.status === Image.Error

        width: root.width
        height: root.height
        clip: true
        onDoneChanged: if (done && root.coming === slot) root.come(slot)

        Image {
            id: image
            width: root.width
            height: root.height
            source: slot.path === "" ? "" : "file://" + slot.path.split("/").map(encodeURIComponent).join("/")
            // no bigger in memory than it needs
            sourceSize: Qt.size(root.width * root.density, root.height * root.density)
            fillMode: root.fit === "fit" ? Image.PreserveAspectFit : Image.PreserveAspectCrop
            autoTransform: true
            asynchronous: true
            retainWhileLoading: true
        }
    }
    Slot { id: one }
    Slot { id: two }
}
