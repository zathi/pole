import QtQuick
import Quickshell
import qs
import qs.kit
import qs.settings

// The panel that Mod opens, over this screen, in the layout you picked.
Hero {
    id: root

    readonly property bool on: Draft.view.modPanel

    caption: !on ? "Off · a tap of Mod opens nothing" : Draft.count > 0 ? "" : "Press Mod to see it"
    back: [
        Backdrop {},
        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(Dark.bgGround, PanelSpec.shade)
            opacity: root.on ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Motion.fade } }
        }
    ]

    SystemClock {
        id: now
        precision: SystemClock.Minutes
    }
    PanelSketch {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.on ? 0 : PanelSpec.lower
        scale: root.on ? 1 : PanelSpec.smaller
        opacity: root.on ? 1 : 0
        visible: opacity > 0
        Behavior on anchors.verticalCenterOffset { Morph {} }
        Behavior on scale { Morph {} }
        Behavior on opacity { NumberAnimation { duration: Motion.fade } }
        layout: Draft.view.panelLayout
        moves: true
        date: now.date
        clock: Draft.view.clock
        k: Math.min((parent.width - 2 * PanelSpec.bannerIn) / PanelSpec.wide, (root.tall - 2 * PanelSpec.bannerIn) / PanelSpec.high)
    }
}
