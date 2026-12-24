import QtQuick
import qs.kit

// What stands on the Stage: the Mod panel, or the launcher in tiles. It says where its
// tiles are and draws what is on them. The stage owns the window, the scrim, the field,
// the keyboard and every movement. Its place is the field's top left corner.
FocusScope {
    id: root

    // ── what it gives ────────────────────────────────────────────────────
    property var rects: [] // [{ key, x, y, width, height, under }], without the field
    // The rect it closes to, once something in it was chosen: set before "done". It stays a
    // moment longer then, so what was not chosen can leave first
    property var anchor
    property Item keys // hears the field's keys before the field
    property string hint
    property bool busy: false // it is still looking

    // Its rects follow something else that moves, like a list that scrolls: the grounds are
    // just there. Only while still.
    property bool sliding: false

    signal done // something was used: close

    // ── what the stage gives it ──────────────────────────────────────────
    // { act, pieces, still, field, typed, width }. While still is false the stage draws the
    // grounds, and what is on a tile is cut by cut(). typed: it opened by typing on the
    // panel, so the field has the text already.
    property var stage
    property bool here: false // it is the one that shows

    // where a tile is at this moment, in these coordinates
    function cut(key: string): rect {
        // while it closes too: the grounds are still its own. The field is always here
        return here || stage.act === root ? stage.pieces.room(key) : stage.pieces.roomBefore(key);
    }

    property real shown: 0

    function come(wait: int): void {
        turn(1, wait, Motion.fade);
    }
    function go(wait = 0): void {
        turn(0, wait, Motion.delay);
    }
    function turn(to: int, wait: int, time: int): void {
        fading.stop();
        pause.duration = Motion.ms(wait);
        fade.to = to;
        fade.duration = time;
        fading.start();
    }

    opacity: shown
    visible: shown > 0 || here
    enabled: here

    SequentialAnimation {
        id: fading
        PauseAnimation { id: pause }
        Morph { id: fade; target: root; property: "shown" }
    }
}
