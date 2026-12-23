import QtQuick
import qs
import qs.kit
import qs.settings

// The key that opens the launcher, and how many of the others are set.
Hero {
    id: root

    readonly property var first: Binds.all[0]
    readonly property var bind: Binds.of(first.id)
    readonly property int set: Binds.all.filter(a => Binds.of(a.id)).length

    aside: "Pole does not change niri's config"
    caption: NiriFile.why !== "" ? "niri's config cannot be read: " + NiriFile.why : `${set} of ${Binds.all.length} are in niri's config`

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: (root.height - Livery.sizeHeightDefault - Spec.heroBottom - height) / 2
        spacing: Spec.gap

        Label {
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeCaptionPointer
            color: Livery.textSecondary
            text: "Launcher"
        }
        BigKeys { bind: root.bind?.name ?? root.first.key }
    }
}
