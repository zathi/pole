import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The volume, and the way to change it: drag the bar, or scroll anywhere here.
Hero {
    id: root

    readonly property bool ready: Audio.available && !Audio.muted

    function nudge(by: int): void {
        if (Audio.available)
            Audio.setVolume(Math.max(0, Math.min(100, Audio.volume + by)));
    }

    drop: Spec.volumeTop
    label: Audio.available ? `Output · ${Audio.nameOf(Audio.sink)}` : "Output"
    title: !Audio.available ? "–" : Audio.volume === 100 ? "MAX" : Audio.volume
    titleColor: ready ? Livery.textPrimary : Livery.textDisabled
    caption: !Audio.available ? Audio.why : Audio.muted ? "Muted" : Draft.view.volumeLimit < 100 ? `Pole stops at ${Draft.view.volumeLimit}%` : ""
    aside: Audio.available ? "Scroll or drag anywhere" : ""
    buttons: [
        Button {
            text: Audio.muted ? "Unmute" : "Mute"
            visible: Audio.available
            onClicked: Audio.mute(!Audio.muted)
        }
    ]

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        enabled: Audio.available
        property real rest: 0 // a touchpad sends a notch in many pieces
        onWheel: event => {
            rest += event.angleDelta.y / Spec.notch;
            const by = Math.trunc(rest);
            rest -= by;
            if (by !== 0)
                root.nudge(by * Spec.volumeStep);
        }
    }

    Item {
        id: bar

        x: Spec.heroPadding
        width: root.width - 2 * x
        height: Spec.volumeBar
        y: root.tall - Spec.heroPadding - height
        z: 1
        visible: Audio.available
        activeFocusOnTab: true
        Accessible.role: Accessible.Slider
        Accessible.name: "Volume"

        Keys.onPressed: event => {
            Modality.keys = true;
            const step = event.modifiers & Qt.ShiftModifier ? 10 : 1;
            const act = {
                [Qt.Key_Left]: () => root.nudge(-step),
                [Qt.Key_Right]: () => root.nudge(step),
                [Qt.Key_Home]: () => Audio.setVolume(0),
                [Qt.Key_End]: () => Audio.setVolume(100)
            };
            if (!act[event.key])
                return;
            act[event.key]();
            event.accepted = true;
        }

        Sectors {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: Spec.volumeBar
            radius: Livery.radiusControlL
            gap: Spec.volumeGap
            value: Audio.volume / 100
            lit: root.ready ? Livery.textPrimary : Livery.textDisabled
            unlit: Livery.lineDefault

            // the highest pole sets
            Rectangle {
                x: parent.width * Draft.view.volumeLimit / 100 - width / 2
                y: (parent.height - height) / 2
                width: Spec.awayMark
                height: parent.height + 2 * Spec.bleed
                radius: width / 2
                color: Livery.signalCaution
                visible: Draft.view.volumeLimit < 100
            }

            FocusRing {
                on: bar.activeFocus && Modality.keys
                around: parent.radius
            }
        }
        MouseArea {
            anchors.fill: parent
            preventStealing: true
            cursorShape: Qt.PointingHandCursor

            function follow(x: real): void {
                Audio.setVolume(Math.round(100 * Math.max(0, Math.min(1, x / width))));
            }

            onPressed: event => {
                Modality.keys = false;
                bar.forceActiveFocus(Qt.MouseFocusReason);
                follow(event.x);
            }
            onPositionChanged: event => { if (pressed) follow(event.x); }
        }
    }
}
