import QtQuick
import qs

// Mono 10 in capitals: what a group of rows is.
Label {
    type: Livery.typeLabelPointer
    font.pixelSize: Spec.labelSmall
    font.weight: Spec.partWeight
    font.letterSpacing: Spec.labelSmallTracking * Spec.labelSmall
    font.capitalization: Font.AllUppercase
    color: Livery.textTertiary
}
