import QtQuick
import qs

// Mono 10: what a group of rows is. livery's boards draw it in capitals; Pole
// writes it in sentence case, like all its text.
Label {
    id: root

    type: Livery.typeLabelPointer
    font.pixelSize: Spec.labelSmall * grow
    font.weight: Spec.partWeight
    font.letterSpacing: Spec.labelSmallTracking * Spec.labelSmall
    color: root.look.textTertiary
}
