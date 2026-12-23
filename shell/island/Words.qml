import QtQuick
import Quickshell
import qs
import qs.kit
import qs.island

// Text on the island: never under 10 px on screen, and drawn as curves when the
// island is scaled.
Label {
    readonly property real k: QsWindow.window?.k ?? 1

    color: Livery.textPrimary
    font.pixelSize: Math.max(type.size, Spec.typeMin / k)
    renderType: k === 1 ? Text.QtRendering : Text.CurveRendering
}
