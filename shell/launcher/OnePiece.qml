import QtQuick
import qs
import qs.launcher

// The launcher in one piece, with a field of its own.
FocusScope {
    id: root

    property alias query: input.text
    property alias cursor: input.cursorPosition
    readonly property alias field: input
    property bool low: false // over the dock: the results on top, the field under them
    property real middle: -1 // of what was opened, from the top; the shape folds there

    signal done // something was opened: close, and start clean next time

    function renew(): void {
        middle = -1;
        view.renew();
    }

    focus: true
    implicitHeight: look.implicitHeight

    View {
        id: view
        field: input
        query: input.text
        onDone: {
            root.middle = look.middleOf(chosen);
            root.done();
        }
    }
    QueryInput {
        id: input
        parent: look.slot
        anchors.left: parent?.left
        anchors.right: parent?.right
        anchors.verticalCenter: parent?.verticalCenter
        placeholder: "Apps, files, settings, actions"
        served: Shared.handing
        readOnly: view.chosen !== ""
        Keys.forwardTo: [view.ears]
    }
    ListLook {
        id: look
        width: parent.width
        view: view
        low: root.low
    }
}
