import QtQuick
import qs
import qs.kit
import qs.settings

// On a page whose choices are niri's: they are kept, and niri does not have them yet.
Card {
    at: "top"

    Item {
        width: parent?.width ?? 0
        height: words.implicitHeight + 2 * Spec.rowPadding

        Label {
            id: words
            x: Livery.spacePanel
            y: Spec.rowPadding
            width: parent.width - 2 * x
            type: Livery.typeCaptionPointer
            color: look.textSecondary
            wrapMode: Text.WordWrap
            text: "What you save here is kept, and is not in effect in niri yet"
        }
    }
}
