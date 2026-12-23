import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.settings

// From one time to another, on the 24 hours of a day: drag an end, or step it with
// the arrows. The hours it is on are lit. It goes over midnight as well.
Item {
    id: root

    required property string from // two settings that are times
    required property string to
    property string title
    property string text
    property string starts: "From"
    property string ends: "To"
    property color lit: look.textPrimary

    readonly property var look: Look.of(QsWindow.window)
    readonly property int start: Config.minutes(Draft.base[from])
    readonly property int end: Config.minutes(Draft.base[to])

    function within(minute: real): bool {
        return Config.within(minute, start, end);
    }

    width: parent?.width ?? 0
    implicitHeight: words.height + line.height + 3 * Livery.spaceControls

    Column {
        id: words
        x: Livery.spacePanel
        y: Livery.spaceControls
        width: parent.width - 2 * x

        Label {
            type: Livery.typeTitlePointer
            color: root.enabled ? root.look.textPrimary : root.look.textDisabled
            text: root.title
        }
        Label {
            width: parent.width
            type: Livery.typeCaptionPointer
            color: root.enabled ? root.look.textTertiary : root.look.textDisabled
            wrapMode: Text.WordWrap
            text: root.text
        }
    }
    Item {
        id: line
        x: Livery.spacePanel
        anchors.top: words.bottom
        anchors.topMargin: Livery.spaceControls
        width: parent.width - 2 * x
        height: 2 * Spec.awayLabel + Spec.awayTall

        Repeater {
            model: 25

            Rectangle {
                required property int index
                readonly property bool on: root.within(index * 60 % 1440)

                x: index / 24 * line.width - width / 2
                y: Spec.awayLabel + (Spec.awayTall - height) / 2
                width: Kit.Spec.tickWidth
                height: index % 6 === 0 ? Kit.Spec.tickMajor : Kit.Spec.tickMinor
                radius: Kit.Spec.tickRadius
                color: !root.enabled ? root.look.lineDefault : index === 16 ? root.look.signalCaution : on ? root.lit : root.look.lineDefault // hour 16 as in the kit's Ruler
            }
        }
        // one name over the line and the other under it, so that two close ends never touch
        End { setting: root.from; called: root.starts }
        End { setting: root.to; called: root.ends; under: true }
    }

    component End: Item {
        id: mark

        property string setting
        property string called
        property bool under: false
        readonly property int value: Config.minutes(Draft.base[setting])
        readonly property int other: under ? root.start : root.end

        // never both at one time, which would be no time at all
        function choose(to: int): void {
            const minute = (to + 1440) % 1440;
            if (minute === value || minute === other)
                return;
            Draft.put({ [setting]: Config.hour(minute) });
            Draft.show(setting, "");
        }

        x: value / 1440 * line.width - width / 2
        y: Spec.awayLabel
        width: Livery.sizeTargetPointer
        height: Spec.awayTall
        activeFocusOnTab: enabled
        Accessible.role: Accessible.Slider
        Accessible.name: name.text

        Keys.onPressed: event => {
            Modality.keys = true;
            const by = { [Qt.Key_Left]: -Spec.hoursStep, [Qt.Key_Right]: Spec.hoursStep }[event.key];
            if (!by)
                return;
            choose(value + by);
            event.accepted = true;
        }

        Rectangle {
            id: post
            anchors.centerIn: parent
            width: hand.containsMouse || hand.pressed ? Spec.awayMarkHeld : Spec.awayMark
            height: parent.height
            radius: width / 2
            color: mark.enabled ? root.look.textPrimary : root.look.textDisabled

            FocusRing {
                on: mark.activeFocus && Modality.keys
                around: post.radius
            }
        }
        Label {
            id: name
            // inside the line at both of its ends
            x: Math.max(-mark.x, Math.min(line.width - mark.x - width, (mark.width - width) / 2))
            y: mark.under ? mark.height : -height
            height: Spec.awayLabel
            type: Livery.typeLabelPointer
            font.letterSpacing: 0
            color: mark.enabled ? root.look.textBody : root.look.textDisabled
            text: `${mark.called} · ${Pages.say(mark.setting, Draft.base[mark.setting])}`
        }
        MouseArea {
            id: hand
            x: Math.min(0, name.x)
            y: mark.under ? 0 : -Spec.awayLabel
            width: Math.max(mark.width, name.x + name.width) - x
            height: mark.height + Spec.awayLabel
            hoverEnabled: true
            preventStealing: true
            cursorShape: Qt.SizeHorCursor
            onPressed: {
                Modality.keys = false;
                mark.forceActiveFocus(Qt.MouseFocusReason);
            }
            onPositionChanged: event => {
                if (!pressed)
                    return;
                const at = mapToItem(line, event.x, 0).x / line.width * 1440;
                mark.choose(Math.max(0, Math.min(1440 - Spec.hoursStep, Math.round(at / Spec.hoursStep) * Spec.hoursStep)));
            }
        }
    }
}
