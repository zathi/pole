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

    y: (parent?.height ?? 0) + Spec.anchorGap
    z: Livery.layerPopover
    margins: Spec.anchorGap
    padding: 0
    closePolicy: T.Popup.NoAutoClose
    onWantedChanged: {
        if (wanted && text !== "")
            wait.restart();
        else {
            wait.stop();
            close();
        }
    }

    background: Surface { radius: Livery.radiusControlS }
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
