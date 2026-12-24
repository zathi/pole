import QtQuick
import Quickshell
import qs
import qs.kit
import qs.island

// The time. With the pointer on it, the seconds too: they come out on its right,
// and it ticks by the second only while they show.
Item {
    id: root

    property var type: Livery.typeLabelPointer
    property var after: type // the seconds, am and pm: beside a large time small, on its baseline
    property real size: type.size
    property int weight: type.weight
    property real tracking: type.tracking
    readonly property bool seconds: pointer.hovered

    implicitWidth: time.implicitWidth + tail.width + half.implicitWidth
    implicitHeight: Math.round(type.lineHeight * size)

    // a fixed line height hides where the baseline is, and the line is centred here
    component Part: Words {
        y: (root.implicitHeight - implicitHeight) / 2
        lineHeightMode: Text.ProportionalHeight
        lineHeight: 1
        type: root.type
        font.pixelSize: root.size
        font.weight: root.weight
        font.letterSpacing: root.tracking * root.size
        font.features: ({ tnum: 1 }) // every digit as wide as the next
        color: Livery.textPrimary
    }
    Part {
        id: time
        text: Dates.digits(clock.date, Dates.twelve)
    }
    component After: Part {
        y: time.y + time.baselineOffset - baselineOffset
        type: root.after
        font.pixelSize: type === root.type ? root.size : type.size
        font.weight: type === root.type ? root.weight : type.weight
        font.letterSpacing: type === root.type ? root.tracking * root.size : type.tracking * type.size
    }
    After {
        id: half
        x: tail.x + tail.width
        text: Dates.half(clock.date, Dates.twelve)
    }
    Item {
        id: tail
        x: time.implicitWidth
        width: root.seconds ? second.implicitWidth : 0
        height: parent.height
        opacity: root.seconds ? 1 : 0
        clip: true
        Behavior on width { NumberAnimation { duration: Motion.fade; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Motion.fade } }

        After {
            id: second
            text: ":" + Dates.two(clock.seconds)
        }
    }

    SystemClock {
        id: clock
        precision: root.seconds || tail.width > 0 ? SystemClock.Seconds : SystemClock.Minutes
    }
    HoverHandler {
        id: pointer
        margin: Spec.clockSlack
        enabled: root.enabled
    }
}
