import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.island

// What plays, beside the island: the cover and the sound. Under the pointer also
// its name and the buttons.
Item {
    id: root

    property bool open: false
    readonly property real start: cover.there ? Spec.coverSide + cover.width + Spec.satelliteGap : Spec.barsSide

    implicitWidth: start + (open ? more.width + Spec.satelliteGap : 0) + level.width + Spec.barsSide

    Cover {
        id: cover
        x: Spec.coverSide
        anchors.verticalCenter: parent.verticalCenter
        side: Spec.satelliteCover
        radius: Spec.satelliteCoverRadius
        source: Players.cover
        opacity: Players.playing ? 1 : Spec.paused
    }
    Row {
        id: more
        x: root.start
        height: parent.height
        spacing: Spec.satelliteGap
        visible: opacity > 0
        opacity: root.open ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: root.open ? Motion.fade : Motion.delay } }

        Words {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Spec.satelliteTitle)
            type: Livery.typeCaptionPointer
            elide: Text.ElideRight
            text: Players.title
        }
        Row {
            anchors.verticalCenter: parent.verticalCenter

            Key { glyph: "skipPrevious"; name: "Previous"; enabled: Players.current?.canGoPrevious ?? false; onClicked: Players.previous() }
            Key {
                glyph: Players.playing ? "pause" : "play"
                name: glyph
                enabled: Players.current?.canTogglePlaying ?? false
                onClicked: Players.toggle()
            }
            Key { glyph: "skipNext"; name: "Next"; enabled: Players.current?.canGoNext ?? false; onClicked: Players.next() }
        }
    }
    Level {
        id: level
        x: root.width - Spec.barsSide - width
        anchors.verticalCenter: parent.verticalCenter
        values: Beside.bars
        ink: enabled ? Livery.textPrimary : Livery.textDisabled // the window may be dark for a cover, this pill is not
        enabled: Players.playing && !Audio.muted
    }

    component Key: Transport {
        side: Spec.satelliteButton
        radius: Livery.radiusControlS
        activeFocusOnTab: false
        iconSize: Kit.Spec.icon
    }
}
