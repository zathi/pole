pragma Singleton

import QtQuick
import Quickshell
import qs

// What covers the page behind a dialog, in every theme.
Singleton {
    readonly property color scrim: Qt.alpha(Livery.palettes.dark["bg.float"], Spec.scrim)
}
