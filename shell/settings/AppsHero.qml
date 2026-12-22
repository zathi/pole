import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.kit
import qs.config
import qs.launcher
import qs.settings

// What opens by itself, in its order; the pinned apps while nothing does.
Hero {
    id: root

    readonly property var opens: Config.base.openAtLogin.map(id => Apps.find(id)).filter(a => a)
    readonly property var apps: opens.length > 0 ? opens : Apps.pinned

    title: "apps"
    caption: opens.length === 1 ? "1 app opens when you sign in" : opens.length > 1 ? `${opens.length} apps open when you sign in, in this order`
        : "nothing opens by itself · these are in the launcher"

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Spec.heroPadding
        y: Spec.heroPadding
        spacing: Spec.gap
        opacity: root.rest
        visible: opacity > 0

        Repeater {
            model: root.apps.slice(0, Spec.generations)

            IconImage {
                required property var modelData
                implicitSize: Livery.sizeHeightField
                source: Quickshell.iconPath(modelData.icon, true)
            }
        }
    }
}
