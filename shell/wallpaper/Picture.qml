import QtQuick
import qs.kit

// An image, and how the next one takes its place: at once, or over the one before in three
// sectors, one after the other. It waits until the next one is read.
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
        wipe.complete(); // the one before arrives at once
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
        if (change === "wipe" && !Motion.reduced && slot.path !== "")
            wipe.restart();
        else
            last.path = "";
    }

    onPathChanged: take()
    Component.onCompleted: if (path !== "" && front.path !== path) take()

    // how far open each sector is
    property real first: 0
    property real second: 0
    property real third: 0
    ParallelAnimation {
        id: wipe
        onStopped: (root.front === one ? two : one).path = ""

        Sector { property: "first" }
        SequentialAnimation {
            PropertyAction { target: root; property: "second"; value: 0 }
            PauseAnimation { duration: Motion.ms(Spec.sector) }
            Sector { property: "second" }
        }
        SequentialAnimation {
            PropertyAction { target: root; property: "third"; value: 0 }
            PauseAnimation { duration: Motion.ms(2 * Spec.sector) }
            Sector { property: "third" }
        }
    }
    component Sector: Morph {
        target: root
        from: 0
        to: 1
        duration: Motion.ms(Spec.full)
    }

    // The new image three times, over the one before. Qt keeps one copy of it: they ask
    // for the same file in the same size.
    Repeater {
        model: wipe.running ? 3 : 0

        Item {
            id: sector

            required property int index
            readonly property real open: [root.first, root.second, root.third][index]
            readonly property real from: Math.round(root.width * index / 3)

            z: 1
            x: from
            width: Math.ceil((Math.round(root.width * (index + 1) / 3) - from) * open)
            height: root.height
            clip: true

            Copy {
                path: root.front.path
                x: -sector.from - root.width * Spec.sectorShift * (1 - sector.open)
            }
        }
    }

    component Slot: Item {
        id: slot

        property string path
        readonly property bool done: path === "" || image.status === Image.Ready || image.status === Image.Error

        width: root.width
        height: root.height
        // while it changes the new one is only in its sectors
        visible: slot === root.front ? !wipe.running : wipe.running
        onDoneChanged: if (done && root.coming === slot) root.come(slot)

        Copy {
            id: image
            path: slot.path
        }
    }
    component Copy: Image {
        property string path

        width: root.width
        height: root.height
        source: path === "" ? "" : "file://" + path.split("/").map(encodeURIComponent).join("/")
        // no bigger in memory than it needs
        sourceSize: Qt.size(root.width * root.density, root.height * root.density)
        fillMode: root.fit === "fit" ? Image.PreserveAspectFit : Image.PreserveAspectCrop
        autoTransform: true
        asynchronous: true
        retainWhileLoading: true
    }
    Slot { id: one }
    Slot { id: two }
}
