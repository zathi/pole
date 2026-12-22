import QtQuick
import qs

// Mono 10: what a group of rows is. livery draws it in capitals; Pole writes
// everything in lowercase.
Label {
    id: root

    type: Livery.typeLabelPointer
    font.pixelSize: Spec.labelSmall
    font.weight: Spec.partWeight
    font.letterSpacing: Spec.labelSmallTracking * Spec.labelSmall
    color: root.look.textTertiary
}
