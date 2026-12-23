import QtQuick
import Quickshell
import qs
import qs.kit
import qs.config
import qs.settings

// The minutes without touching anything, on a line: drag a mark, or step it with
// the arrows, to one of the times it can have. The end of the line is never.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)
    readonly property var over: ["standbyAfter", "lockAfter"].filter(n => Draft.profileSet(Config.profile)[n] !== undefined)

    // 0 is never
    function place(minutes: int): real {
        return minutes === 0 ? 1 : Spec.awayPart * minutes / Spec.awayMinutes;
    }

    implicitHeight: words.height + line.height + Livery.spaceControls + 2 * Livery.spaceControls

    Column {
        id: words
        x: Livery.spacePanel
        y: Livery.spaceControls
        width: parent.width - 2 * x

        Label {
            type: Livery.typeTitlePointer
            text: "When idle"
        }
        Label {
            width: parent.width
            type: Livery.typeCaptionPointer
            color: root.look.textTertiary
            wrapMode: Text.WordWrap
            text: root.over.length > 0 ? `${Pages.capital(Config.profile)} has its own: ${root.over.map(n => `${Pages.settings[n].title} ${Pages.say(n, Draft.profileSet(Config.profile)[n])}`).join(", ")}. This is for the rest of the time`
                : "Drag a mark; standby is a black screen with a dim clock, and never later than the lock"
        }
    }
    Item {
        id: line
        x: Livery.spacePanel + Spec.awayMark
        anchors.top: words.bottom
        anchors.topMargin: Livery.spaceControls
        width: parent.width - 2 * x
        height: 2 * Spec.awayLabel + Spec.awayTall

        Rectangle {
            id: track
            y: Spec.awayLabel + (Spec.awayTall - height) / 2
            width: parent.width
            height: Spec.awayLine
            radius: height / 2
            color: root.look.lineDefault
        }
        Rectangle {
            y: track.y
            width: standby.x + standby.width / 2
            height: track.height
            radius: height / 2
            color: root.look.textPrimary
            visible: standby.enabled
        }
        // under the line, until the name of standby needs the place
        Label {
            id: never
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: Spec.awayLabel
            type: Livery.typeLabelPointer
            font.letterSpacing: 0
            color: root.look.textTertiary
            text: "Never"
            opacity: standby.x + standby.labelEnd + Livery.spaceIconLabel > x ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: Motion.fade } }
        }

        // one name under the line and the other over it, so that two close marks never touch
        Mark {
            id: standby
            setting: "standbyAfter"
            called: "Standby"
            enabled: Draft.base.standby
            under: true
            most: Config.latest(Draft.base)
        }
        Mark {
            id: lock
            setting: "lockAfter"
            called: "Lock"
            enabled: Draft.base.lockByItself
        }
    }

    component Mark: Item {
        id: mark

        property string setting
        property string called
        property bool under: false
        readonly property real labelEnd: name.x + name.width
        property real most: Infinity
        property int beside: 0 // where standby was when this began to move
        readonly property int value: Draft.base[setting]
        readonly property var stops: Config.all[setting].of.filter(m => m <= most).sort((a, b) => root.place(a) - root.place(b))
        readonly property color ink: enabled ? root.look.textPrimary : root.look.textDisabled

        function choose(to: int): void {
            if (to === value)
                return;
            // the lock takes standby along, and gives it back until it is let go
            Draft.put(hand.pressed && setting === "lockAfter" ? { lockAfter: to, standbyAfter: beside } : { [setting]: to });
            Draft.show(setting, "");
        }

        x: root.place(value) * line.width - width / 2
        y: Spec.awayLabel
        width: Livery.sizeTargetPointer
        height: Spec.awayTall
        activeFocusOnTab: enabled
        Accessible.role: Accessible.Slider
        Accessible.name: name.text
        Behavior on x { Morph {} }

        Keys.onPressed: event => {
            Modality.keys = true;
            const by = { [Qt.Key_Left]: -1, [Qt.Key_Right]: 1 }[event.key];
            if (!by)
                return;
            choose(stops[Math.max(0, Math.min(stops.length - 1, stops.indexOf(value) + by))]);
            event.accepted = true;
        }

        Rectangle {
            id: post
            anchors.centerIn: parent
            width: hand.containsMouse || hand.pressed ? Spec.awayMarkHeld : Spec.awayMark
            height: parent.height
            radius: width / 2
            color: mark.ink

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
            color: mark.enabled ? root.look.textBody : root.look.textTertiary
            text: `${mark.called} · ${mark.enabled ? Pages.say(mark.setting, mark.value) : "off"}`
        }
        MouseArea {
            id: hand
            // over its name too: with both marks at one place, each is held by its own
            x: Math.min(0, name.x)
            y: mark.under ? 0 : -Spec.awayLabel
            width: Math.max(mark.width, name.x + name.width) - x
            height: mark.height + Spec.awayLabel
            hoverEnabled: true
            preventStealing: true
            cursorShape: Qt.SizeHorCursor
            onPressed: {
                Modality.keys = false;
                mark.beside = Draft.base.standbyAfter;
                mark.forceActiveFocus(Qt.MouseFocusReason);
            }
            onPositionChanged: event => {
                if (!pressed)
                    return;
                const at = mapToItem(line, event.x, 0).x / line.width;
                mark.choose(mark.stops.reduce((a, b) => Math.abs(root.place(b) - at) < Math.abs(root.place(a) - at) ? b : a));
            }
        }
    }
}
