import QtQuick
import Quickshell
import qs

// A group of items that is one tab stop. Arrows move inside it, Home and End
// jump to the ends, and Tab comes back to the last item used.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property int count: 0
    property int index: 0
    property bool horizontal: true
    property bool vertical: false
    property bool wraps: true
    property bool ticks: false // Space selects instead of opening
    property var usable: i => true
    property var claim: key => false // a part's own keys come first: true when it took one
    readonly property bool ringed: activeFocus && Modality.keys

    signal moved(int index)
    signal picked(int index) // Enter, and Space unless it ticks
    signal ticked(int index)

    function go(to: int, by: int): void {
        for (let n = 0, i = to; n < count; n++, i += by) {
            if (wraps)
                i = (i + count) % count;
            else if (i < 0 || i >= count)
                return;
            if (!usable(i))
                continue;
            index = i;
            moved(i);
            return;
        }
    }

    activeFocusOnTab: true

    Keys.onPressed: event => {
        Modality.keys = true;
        const act = {
            [Qt.Key_Home]: () => go(0, 1),
            [Qt.Key_End]: () => go(count - 1, -1),
            [Qt.Key_Return]: () => picked(index),
            [Qt.Key_Enter]: () => picked(index),
            [Qt.Key_Space]: () => ticks ? ticked(index) : picked(index)
        };
        if (horizontal) {
            act[Qt.Key_Left] = () => go(index - 1, -1);
            act[Qt.Key_Right] = () => go(index + 1, 1);
        }
        if (vertical) {
            act[Qt.Key_Up] = () => go(index - 1, -1);
            act[Qt.Key_Down] = () => go(index + 1, 1);
        }
        if (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
            return;
        if (!claim(event.key)) {
            if (!act[event.key])
                return;
            act[event.key]();
        }
        event.accepted = true;
    }
}
