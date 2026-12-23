import QtQuick
import Quickshell.Widgets
import qs
import qs.kit
import qs.services
import qs.center

// Volume or brightness in the corner: three sectors, one over the other, that fill from
// the bottom. Drag on them, or use the wheel.
Item {
    id: root

    property string what: "volume" // or brightness
    readonly property bool sound: what === "volume"
    readonly property int value: sound ? Audio.volume : Backlight.percent
    readonly property bool off: sound && Audio.muted

    Row {
        id: head
        x: Spec.tallPadding
        y: Spec.tallPadding
        spacing: Spec.tallIconGap

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: root.what
            size: Spec.tallIcon
            color: root.off ? Livery.textDisabled : Livery.textSecondary
        }
        When {
            anchors.verticalCenter: parent.verticalCenter
            color: root.off ? Livery.textSecondary : Livery.textPrimary
            text: root.off ? "Muted" : root.value === 100 ? "MAX" : root.value
        }
    }
    Item {
        id: track
        x: Spec.tallPadding
        y: head.y + head.height + Spec.tallGap
        width: root.width - 2 * x
        height: root.height - Spec.tallPadding - y

        Repeater {
            model: 3

            ClippingRectangle {
                id: sector
                required property int index // from the bottom
                readonly property real lit: Math.max(0, Math.min(1, root.value / 100 * 3 - index))
                readonly property bool loud: root.sound && !root.off && index * 100 / 3 >= Audio.loud - 1

                width: track.width
                height: (track.height - 2 * Spec.sectorGap) / 3
                y: (2 - index) * (height + Spec.sectorGap)
                radius: Spec.sectorRadius
                color: Livery.lineDefault

                Rectangle {
                    y: parent.height - height
                    width: parent.width
                    height: parent.height * sector.lit
                    color: root.off ? Livery.textDisabled : sector.loud ? Livery.signalCaution : Livery.textPrimary
                }
            }
        }
        MouseArea {
            anchors.fill: parent
            function to(y: real): void {
                const value = Math.round(100 * Math.max(0, Math.min(1, 1 - y / height)));
                root.sound ? Audio.setVolume(value) : Backlight.set(value);
            }
            onPressed: event => to(event.y)
            onPositionChanged: event => to(event.y)
            onWheel: event => {
                const by = event.angleDelta.y;
                if (by !== 0)
                    (root.sound ? Audio : Backlight).step(by > 0, event.modifiers & Qt.ShiftModifier);
            }
        }
    }
}
