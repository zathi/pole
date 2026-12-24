import QtQuick
import qs
import qs.kit
import qs.launcher

// One of the things in Rows. It glides while it stays, fades in where it goes when it
// is new, and fades out where it was. Turned round halfway, it goes on from there.
Item {
    id: root

    required property string modelData // its key
    required property Rows rows
    readonly property var place: rows.plan[modelData] ?? null
    property var spot: ({}) // its place, or the last one it had
    readonly property bool leaving: place === null
    property int wait: rows.settled ? Motion.ms(Spec.rowWait) : 0 // before it shows
    property bool made: false
    property real shown: 0

    function show(after: int): void {
        go.stop();
        pause.duration = after;
        come.restart();
    }

    x: spot.x ?? 0
    y: spot.y ?? 0
    width: spot.width ?? 0
    height: spot.height ?? 0
    opacity: shown
    enabled: !leaving

    onPlaceChanged: {
        if (!place)
            return;
        // the turn it waited for was that of another place
        const early = made && rows.settled && come.running && shown === 0 && place.y !== spot.y;
        spot = place;
        if (early)
            show(Motion.ms(Spec.rowWait));
    }
    onLeavingChanged: {
        if (!made)
            return;
        if (!leaving) {
            show(0);
        } else {
            come.stop();
            go.restart();
        }
    }
    Component.onCompleted: {
        if (place)
            spot = place;
        made = true;
        show(wait);
    }

    Behavior on x { enabled: root.made && root.rows.settled; Morph {} }
    Behavior on y { enabled: root.made && root.rows.settled; Morph {} }
    Behavior on height { enabled: root.made && root.rows.settled; Morph {} }

    SequentialAnimation {
        id: come
        PauseAnimation { id: pause }
        NumberAnimation { target: root; property: "shown"; to: 1; duration: Motion.fade }
    }
    SequentialAnimation {
        id: go
        NumberAnimation { target: root; property: "shown"; to: 0; duration: Motion.delay }
        ScriptAction { script: root.rows.drop(root.modelData) }
    }
}
