import QtQuick
import qs
import qs.kit
import qs.center

// One piece of the panel, where its layout puts it. A click on it stays on it. While the
// pieces move the stage draws the ground, and what is on this one stays where it will be,
// cut by its piece.
FocusScope {
    id: root

    required property var act // of the stage: Board.qml
    required property string key // in the act's rects
    property var place: act.places[key] // [x, y, width, height], or undefined where there is none
    readonly property bool still: act.stage?.still ?? false
    readonly property rect cut: {
        if (still || !act.stage)
            return Qt.rect(0, 0, width, height);
        const room = act.cut(key);
        return Qt.rect(room.x - x, room.y - y, room.width, room.height);
    }
    default property alias content: inside.data

    x: place?.[0] ?? 0
    y: place?.[1] ?? 0
    width: place?.[2] ?? 0
    height: place?.[3] ?? 0
    visible: place !== undefined

    // it takes the place of others while the panel is open
    function rise(): void {
        if (!still)
            return;
        inside.opacity = 0;
        rising.restart();
    }
    onVisibleChanged: if (visible) rise()

    SequentialAnimation {
        id: rising
        PauseAnimation { duration: Motion.ms(Spec.after) }
        Morph { target: inside; property: "opacity"; to: 1; duration: Motion.fade }
    }

    MouseArea { anchors.fill: parent }
    Elevation {
        anchors.fill: parent
        elevation: Spec.elevation(Livery.theme === "light")
        radius: Livery.radiusCard
        visible: root.still && root.act.here
    }
    Ground {
        anchors.fill: parent
        radius: Livery.radiusCard
        visible: root.still && root.act.here
    }
    Item {
        x: root.cut.x
        y: root.cut.y
        width: root.cut.width
        height: root.cut.height
        clip: !root.still

        Item {
            id: inside
            x: -root.cut.x
            y: -root.cut.y
            width: root.width
            height: root.height
        }
    }
}
