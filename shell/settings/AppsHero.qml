import QtQuick
import Quickshell
import Quickshell.Widgets
import qs
import qs.kit
import qs.launcher
import qs.settings

// What opens by itself, in its order, or the search you are picking.
Hero {
    id: root

    readonly property var opens: Draft.view.openAtLogin.map(id => Apps.find(id)).filter(a => a)
    readonly property bool web: Draft.touched === "webSearch"

    label: web ? "the web is searched with" : ""
    title: web ? Draft.view.webSearch.replace(/^https?:\/\/(www\.)?/, "").split("/")[0] : opens.length === 0 ? "apps" : ""
    caption: web ? "only when you ask" : opens.length === 1 ? "1 app opens when you sign in" : opens.length > 1 ? `${opens.length} apps open when you sign in, in this order`
        : "nothing opens by itself"

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: (root.height - Livery.sizeHeightDefault - Spec.heroBottom - height) / 2
        spacing: Spec.gap
        visible: !root.web

        Repeater {
            model: root.opens.slice(0, Spec.generations)

            IconImage {
                required property var modelData
                implicitSize: Math.round(root.mix(Spec.appIcon, Spec.appIconSmall))
                source: Quickshell.iconPath(modelData.icon, true)
            }
        }
    }
}
