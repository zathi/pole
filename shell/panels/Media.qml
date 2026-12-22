import QtQuick
import Quickshell.Widgets
import qs
import qs.kit
import qs.services
import qs.panels

// What is playing, at the bottom of quick settings.
Rectangle {
    id: root

    implicitHeight: Spec.cover + 2 * Livery.spaceControls
    radius: Livery.radiusControlL
    color: Livery.bgGroup

    ClippingRectangle {
        id: cover
        readonly property bool there: image.status === Image.Ready
        x: Livery.spaceControls
        anchors.verticalCenter: parent.verticalCenter
        width: there ? Spec.cover : 0 // never a grey square
        height: Spec.cover
        radius: Livery.radiusControl
        color: "transparent"

        Image {
            id: image
            width: Spec.cover
            height: Spec.cover
            source: Players.cover
            sourceSize: Qt.size(Spec.coverSource, Spec.coverSource)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            retainWhileLoading: true
        }
    }
    Column {
        anchors.left: cover.right
        anchors.leftMargin: cover.there ? Livery.spaceControls : 0
        anchors.right: play.left
        anchors.rightMargin: Livery.spaceControls
        anchors.verticalCenter: parent.verticalCenter

        Label {
            width: parent.width
            elide: Text.ElideRight
            font.weight: Livery.typeTitlePointer.weight
            text: Players.title || Players.source
        }
        Label {
            width: parent.width
            elide: Text.ElideRight
            type: Livery.typeCaptionPointer
            color: Livery.textTertiary
            text: [Players.artist, Players.title ? Players.source : ""].filter(t => t).join(" · ")
        }
    }
    Button {
        id: play
        anchors.right: parent.right
        anchors.rightMargin: Livery.spaceControls
        anchors.verticalCenter: parent.verticalCenter
        kind: "primary"
        icon: Players.playing ? "pause" : "play"
        tip: Players.playing ? "pause" : "play"
        enabled: Players.current?.canTogglePlaying ?? false
        onClicked: Players.toggle()
    }
}
