import QtQuick
import qs

// Says one thing, offers one thing to do, and leaves the way it came after five
// seconds, or later if the pointer is on it. finished shows the chequer once.
Panel {
    id: root

    property color flag: root.look.signalAsk
    property string title
    property string text
    property string action
    property bool finished: false
    property bool stays: false

    signal acted
    signal gone // it is out of sight

    function show(): void {
        open = true;
        clock.restart();
        if (finished)
            strip.play();
    }

    open: false
    radius: Spec.toastRadius
    implicitWidth: Spec.toastWidth
    implicitHeight: words.implicitHeight + 2 * Spec.toastPaddingY
    onVisibleChanged: if (!visible) gone()
    Accessible.role: Accessible.Notification
    Accessible.name: title + ". " + text

    HoverHandler { id: hover }

    Timer {
        id: clock
        interval: Spec.toastHold
        running: root.open && !root.stays && !hover.hovered
        onTriggered: root.open = false
    }

    Point {
        x: Spec.toastPaddingX
        y: Spec.toastPaddingY + (heading.height - height) / 2
        implicitWidth: Spec.toastPoint
        implicitHeight: Spec.toastPoint
        flag: root.flag
    }
    Column {
        id: words
        x: Spec.toastPaddingX + Spec.toastPoint + Livery.spaceControls
        y: Spec.toastPaddingY
        width: parent.width - x - Spec.toastPaddingX - (button.visible ? button.width + Livery.spaceControls : 0)
        spacing: Livery.spaceChip

        Label {
            id: heading
            width: parent.width
            elide: Text.ElideRight
            font.weight: Spec.partWeight
            text: root.title
        }
        Label {
            width: parent.width
            elide: Text.ElideRight
            type: Livery.typeCaptionPointer
            color: root.look.textSecondary
            text: root.text
            visible: text !== ""
        }
        Chequer {
            id: strip
            width: parent.width
            height: Spec.chequerStripHeight
            square: Spec.chequerStripSquare
            radius: Spec.sectorRadius
        }
    }
    Button {
        id: button
        anchors.right: parent.right
        anchors.rightMargin: Spec.toastPaddingX
        anchors.verticalCenter: parent.verticalCenter
        activeFocusOnTab: false // Mod . reaches it, Tab does not
        kind: "ghost"
        size: Livery.sizeHeightDense
        text: root.action
        visible: text !== ""
        onClicked: {
            root.acted();
            root.open = false;
        }
    }
}
