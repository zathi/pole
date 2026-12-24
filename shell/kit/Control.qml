import QtQuick
import Quickshell
import qs

// What every part you can touch shares: hover, press, the focus ring and the
// keys. A part never changes its own value: it signals what was asked and shows
// what it is given, so it is always true to its service. A part inside a group with one tab stop passes the group as focusItem
// and says itself when it is focused.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property string demo: "" // gallery only: hold "hover", "press" or "focus"
    property bool loading: false
    property bool error: false
    property real radius: Livery.radiusControl
    property Item focusItem: root
    property bool focused: activeFocus && Modality.keys
    property var keys: [Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter]
    property bool keyDown: false
    property bool interactive: true

    readonly property bool hovered: demo === "hover" || (demo === "" && enabled && area.containsMouse)
    readonly property bool held: demo === "press" || area.containsPress || keyDown
    readonly property bool ringed: demo === "focus" || (enabled && focused)

    signal clicked

    // hover is one step up from rest, held one step down
    function surface(rest: color): color {
        return held ? root.look.bgGroup : hovered ? root.look.bgHover : rest;
    }

    activeFocusOnTab: interactive && focusItem === root
    onActiveFocusChanged: keyDown = false

    Keys.onPressed: event => {
        Modality.keys = true;
        if (!keys.includes(event.key) || event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
            return;
        event.accepted = true;
        if (event.isAutoRepeat || loading)
            return;
        keyDown = true;
        clicked();
    }
    Keys.onReleased: event => {
        if (!event.isAutoRepeat)
            keyDown = false;
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onPressed: {
            Modality.keys = false;
            root.focusItem.forceActiveFocus(Qt.MouseFocusReason);
        }
        onClicked: if (!root.loading) root.clicked()
    }

    FocusRing {
        on: root.ringed
        around: root.radius
    }
}
