import QtQuick
import Quickshell
import qs
import qs.settings

// The launcher as it opens, over this screen, in the look you picked.
Hero {
    id: root

    caption: Draft.count > 0 ? "" : Pages.finds(Draft.view)
    pictured: true
    back: [
        Backdrop {},
        Rectangle {
            anchors.fill: parent
            color: Qt.alpha(Dark.bgGround, LauncherSpec.shade)
        }
    ]

    LauncherSketch {
        anchors.centerIn: parent
        layout: Draft.view.launcherLook
        moves: true
        grown: Draft.grows(root.QsWindow.window?.screen?.name ?? "")
        k: Math.min(plan.banner * root.tall / LauncherSpec.stage, (parent.width - 2 * LauncherSpec.bannerIn) / plan.size[0])
    }
}
