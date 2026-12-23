import QtQuick
import Quickshell
import qs
import qs.settings

// The panel that Mod opens, over this screen, in the layout you picked.
Hero {
    id: root

    caption: Draft.count > 0 ? "" : "Press Mod to see it"
    back: [
        Backdrop {},
        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(Dark.bgGround, PanelSpec.shade)
        }
    ]

    SystemClock {
        id: now
        precision: SystemClock.Minutes
    }
    PanelSketch {
        anchors.centerIn: parent
        layout: Draft.view.panelLayout
        moves: true
        date: now.date
        clock: Draft.view.clock
        k: Math.min((parent.width - 2 * PanelSpec.bannerIn) / PanelSpec.wide, (root.tall - 2 * PanelSpec.bannerIn) / PanelSpec.high)
    }
}
