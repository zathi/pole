import QtQuick
import qs
import qs.kit
import qs.kit as Kit

// A time in mono, as every one in the panel.
Label {
    type: Livery.typeLabelPointer
    font.pixelSize: Kit.Spec.monoField
    font.letterSpacing: 0
    color: Livery.textSecondary
}
