import QtQuick
import qs
import qs.kit
import qs.services
import qs.island as Island
import qs.center

// Volume or brightness in the corner, on one line. It can be dragged, and past an end the
// kerb takes the push.
Item {
    id: root

    property string what: "volume" // or brightness
    readonly property bool sound: what === "volume"
    readonly property bool off: sound && Audio.muted
    readonly property real real: sound ? Audio.volume : Backlight.percent
    property real drawn: 0 // the bar goes after it, and the number does not wait

    function follow(at: bool): void {
        gliding.stop();
        if (at || slider.held) {
            drawn = real;
        } else {
            gliding.to = real;
            gliding.start();
        }
    }
    onRealChanged: follow(false)
    onWhatChanged: follow(true)
    Component.onCompleted: follow(true)
    Morph {
        id: gliding
        target: root
        property: "drawn"
        duration: Motion.delay
    }

    Connections {
        target: Island.Levels
        enabled: root.visible
        function onPushesChanged(): void {
            root.follow(true); // or it would ask for what is between
            slider.nudge(slider.value > 0 ? 1 : -1);
            release.restart();
        }
    }
    Timer {
        id: release
        interval: Island.Spec.kerbHold
        onTriggered: slider.letGo()
    }

    Icon {
        id: icon
        x: Spec.levelCardPadding
        anchors.verticalCenter: parent.verticalCenter
        name: root.sound ? Audio.icon : root.what
        size: Spec.levelIconWide
        color: root.off ? Livery.textDisabled : Livery.textPrimary
    }
    Slider {
        id: slider
        x: icon.x + icon.width + Spec.levelCardGap
        width: number.x - Spec.levelCardGap - x
        height: Spec.levelBar
        anchors.verticalCenter: parent.verticalCenter
        round: true
        showValue: false
        ground: Livery.bgGroup
        value: root.drawn
        text: root.real >= to ? "MAX" : String(Math.round(root.real))
        high: root.sound && !root.off ? Audio.loud : 100
        Accessible.name: `${root.sound ? "Volume" : "Brightness"} ${text}`
        onMoved: to => root.sound ? Audio.setVolume(to) : Backlight.set(to)
    }
    Label {
        id: number
        anchors.right: parent.right
        anchors.rightMargin: Spec.levelCardPadding
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(Spec.levelValue, implicitWidth) // the bar does not move with the number
        horizontalAlignment: Text.AlignRight
        type: Livery.typeLabelPointer
        font.pixelSize: Spec.levelValueText
        font.letterSpacing: 0
        color: root.off ? Livery.textSecondary : Livery.textPrimary
        text: root.off ? "Muted" : slider.text
    }
}
