pragma Singleton

import QtQuick
import Quickshell
import qs

// Which livery colour does a job livery has no token for. Boards 09 and 09d draw
// their own shades for the primary's hover and the toggle's lip; chosen:
// the nearest colours livery already has instead (2026-12-22). Nothing is mixed.
Singleton {
    readonly property color primaryHover: Livery.textBody
    readonly property color primaryPressed: Livery.textBody
    readonly property color primaryLip: Livery.textSecondary
    readonly property color scrim: Qt.alpha(Livery.palettes.dark["bg.float"], Spec.scrim)
}
