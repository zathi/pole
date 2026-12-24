import QtQuick
import qs
import qs.services
import qs.center

// Volume, brightness, or one over the other. A screen that cannot change its brightness
// has no row for it.
Tile {
    id: root

    property bool volume: true
    property bool brightness: true
    readonly property bool wide: height < Spec.round + 2 * Spec.padding
    property alias arrow: sound.arrow

    signal asked

    Column {
        x: Spec.padding
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - 2 * x
        spacing: root.height < Spec.levelsTall ? Spec.levelsGap : Spec.levelsGapTall

        Level {
            id: sound
            width: parent.width
            wide: root.wide
            icon: Audio.icon
            name: !Audio.available ? "No sound" : Audio.muted ? "Muted" : "Volume"
            value: Audio.volume
            high: Audio.muted ? 100 : Audio.loud
            step: Audio.step
            enabled: Audio.available
            listed: Audio.sinks.length > 0
            visible: root.volume
            onMoved: to => Audio.setVolume(to)
            onAsked: root.asked()
        }
        Level {
            width: parent.width
            wide: root.wide
            icon: "brightness"
            name: "Brightness"
            value: Backlight.percent
            step: Backlight.step
            visible: root.brightness && Backlight.available
            onMoved: to => Backlight.set(to)
        }
    }
}
