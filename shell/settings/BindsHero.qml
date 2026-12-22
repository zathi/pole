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

    title: "keybinds"
    aside: "pole does not change niri's config"
    caption: NiriFile.why !== "" ? "niri's config cannot be read: " + NiriFile.why : `${set} of ${Binds.all.length} are in niri's config`

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Spec.heroPadding
        y: Spec.heroPadding
        spacing: Spec.gap
        opacity: root.rest
        visible: opacity > 0

        Label {
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeCaptionPointer
            color: Dark.textSecondary
            text: "launcher"
        }
        BigKeys { bind: root.bind?.name ?? root.first.key }
    }
}
