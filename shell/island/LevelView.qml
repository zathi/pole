import QtQuick
import qs
import qs.kit
import qs.services
import qs.island

// Volume or brightness: three sectors and the number. 100 reads MAX; muted keeps
// the number and goes grey.
Item {
    id: root

    property string what: "volume"
    readonly property int value: what === "volume" ? Audio.volume : Backlight.percent
    readonly property bool off: what === "volume" && Audio.muted

    Connections {
        target: Levels
        function onPushesChanged(): void {
            kerb.step();
            release.restart();
        }
    }
    Timer {
        id: release
        interval: Spec.kerbHold
        onTriggered: kerb.release()
    }

    Icon {
        id: icon
        x: Spec.glancePadding
        anchors.verticalCenter: parent.verticalCenter
        name: root.what
        color: root.off ? Livery.textDisabled : Livery.textPrimary
    }
    Item {
        id: track

        readonly property bool low: root.value === 0

        x: icon.x + icon.width + Spec.glanceGap
        width: number.x - Spec.glanceGap - x
        height: Spec.levelHeight
        anchors.verticalCenter: parent.verticalCenter

        // the kerb takes its length from the bar, so nothing else moves
        Sectors {
            x: track.low ? kerb.width : 0
            width: track.width - kerb.width
            height: parent.height
            value: root.value / 100
            high: root.what === "volume" && !root.off ? Audio.loud / 100 : 1
            lit: root.off ? Livery.textDisabled : Livery.textPrimary
            unlit: Livery.lineDefault
        }
        Kerb {
            id: kerb
            width: reach
            x: track.low ? 0 : track.width - width
            anchors.verticalCenter: parent.verticalCenter
        }
    }
    Mono {
        id: number
        x: parent.width - Spec.glancePadding - width
        anchors.verticalCenter: parent.verticalCenter
        width: Spec.levelValue
        horizontalAlignment: Text.AlignRight
        font.weight: Spec.clockWeight
        color: root.off ? Livery.textDisabled : Livery.textPrimary
        text: root.value === 100 ? "MAX" : root.value
    }
}
