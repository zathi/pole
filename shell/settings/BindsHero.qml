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

    shaded: false
    caption: NiriFile.why !== "" ? "niri's config cannot be read: " + NiriFile.why : `${set} of ${Binds.all.length} are in niri's config`

    Column {
        anchors.centerIn: parent
        spacing: Spec.gap

        BigKeys {
            anchors.horizontalCenter: parent.horizontalCenter
            bind: root.bind?.name ?? root.first.key
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            type: Livery.typeCaptionPointer
            color: Dark.textSecondary
            text: "launcher"
        }
    }
}
