import QtQuick
import Quickshell.Widgets
import qs
import qs.kit
import qs.services
import qs.lock

// What plays. A click pauses it or lets it go on; the glyph is what a click does.
Control {
    id: root

    implicitWidth: pill.implicitWidth
    implicitHeight: pill.implicitHeight
    radius: height / 2
    enabled: Players.current?.canTogglePlaying ?? false
    Accessible.role: Accessible.Button
    Accessible.name: tip.text
    onClicked: Players.toggle()

    LockPill {
        id: pill
        color: root.held ? Look.lock.bgGroup : root.hovered ? Look.lock.bgHover : Look.lock.bgFloat

        ClippingRectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: Spec.cover
            height: Spec.cover
            radius: Livery.radiusControlS
            color: "transparent"
            visible: art.status === Image.Ready

            Image {
                id: art
                anchors.fill: parent
                source: Players.cover
                sourceSize: Qt.size(2 * Spec.cover, 2 * Spec.cover)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.enabled
            name: Players.playing ? "pause" : "play"
            color: Look.lock.textPrimary
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Spec.trackWidth)
            elide: Text.ElideRight
            color: Players.playing ? Look.lock.textPrimary : Look.lock.textTertiary
            text: [Players.title, Players.artist].filter(t => t !== "").join(" — ")
        }
    }
    FocusRing {
        on: root.ringed
        around: root.radius
    }
    Tooltip {
        id: tip
        text: Players.playing ? "pause" : "play"
        wanted: root.hovered || root.ringed
    }
}
