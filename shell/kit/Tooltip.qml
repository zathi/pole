import QtQuick
import QtQuick.Templates as T
import qs

// Names an icon that has no label, two words at most. Its parent is what it
// names; wanted says the pointer or the keyboard is on it.
T.Popup {
    id: root

    property string text
    property string key
    property bool wanted: false

    // below its parent, or above it when the window ends first
    readonly property real below: (parent?.height ?? 0) + Spec.anchorGap
    readonly property bool above: {
        root.visible; // measure again each time it opens
        const top = parent?.mapToItem(null, 0, 0).y ?? 0;
        return top + below + height + Spec.anchorGap > (parent?.Window.height ?? 0) && top > height + Spec.anchorGap;
    }

    x: Math.round(((parent?.width ?? 0) - width) / 2)
    y: above ? -height - Spec.anchorGap : below
    z: Livery.layerPopover
    margins: Spec.anchorGap
    padding: 0
    implicitWidth: implicitContentWidth
    implicitHeight: implicitContentHeight
    closePolicy: T.Popup.NoAutoClose
    onWantedChanged: {
        if (wanted && text !== "")
            wait.restart();
        else {
            wait.stop();
            close();
        }
    }

    background: Surface {
        radius: Livery.radiusControlS
        color: look.bgControl
    }
    contentItem: TooltipBody {
        text: root.text
        key: root.key
    }

    Timer {
        id: wait
        interval: Spec.tooltipDelay
        onTriggered: root.open()
    }
}
