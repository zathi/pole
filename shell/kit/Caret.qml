import QtQuick
import qs

// Where typing lands.
Rectangle {
    width: Spec.caretWidth
    height: Spec.caretHeight
    color: Livery.signalSelect
    visible: parent?.activeFocus ?? false
}
