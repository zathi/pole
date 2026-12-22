import QtQuick
import QtQuick.Templates as T
import qs

// Holds the page behind a scrim and keeps the keyboard until it closes. Esc
// closes it, and the keyboard goes back to what opened it.
T.Popup {
    id: root

    parent: T.Overlay.overlay
    modal: true
    focus: true
    z: Livery.layerModal
    implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
    implicitHeight: contentItem.implicitHeight + topPadding + bottomPadding
    closePolicy: T.Popup.CloseOnEscape

    T.Overlay.modal: Rectangle {
        color: Tone.scrim
        Behavior on opacity { Morph {} }
    }
}
