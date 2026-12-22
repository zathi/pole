import QtQuick
import qs

// Waiting for a result, where the result will be. Never a spinner.
Sectors {
    value: Spec.loadingValue
    implicitWidth: Spec.loadingWidth
    implicitHeight: Spec.loadingHeight
    gap: Spec.loadingGap
}
