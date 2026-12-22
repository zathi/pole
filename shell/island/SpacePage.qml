import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.island

// Your space: the day, what comes next, and four things to do.
Item {
    id: root

    signal leave

    // true when the key was one of ours
    function key(event: var): bool {
        const surface = { [Qt.Key_S]: "screenshot", [Qt.Key_V]: "clipboard", [Qt.Key_Comma]: "settings" }[event.key];
        if (!surface || !offers(surface))
            return false;
        go(surface);
        return true;
    }
    function offers(surface: string): bool {
        return (Shared.offered[surface] ?? false) || (surface === "screenshot" && Niri.available);
    }
    // niri's own screenshot stands in until Pole has one
    function go(surface: string): void {
        if (Shared.offered[surface]) {
            Shared.show(surface, "");
        } else {
            leave();
            later.start();
        }
    }

    // the island is out of the picture first
    Timer {
        id: later
        interval: Motion.delay + Motion.morph
        onTriggered: Niri.act({ Screenshot: { show_pointer: false, path: null } })
    }

    Column {
        spacing: Spec.dateGap

        Words {
            color: Dark.textSecondary
            text: `${Agenda.weekdays[Agenda.today.getDay()]} ${Agenda.today.getDate()} ${Dates.months[Agenda.today.getMonth()]}`
        }
        Words {
            type: Livery.typeDisplayMPointer
            text: Agenda.time(Agenda.now)
        }
    }

    DayRuler {
        y: Spec.rulerTop
        width: parent.width
    }
    Repeater {
        model: [0, 6, 12, 18, 24]

        Mono {
            required property int modelData
            readonly property real tick: Math.min(root.width, modelData * (root.width - Kit.Spec.tickWidth) / 23)

            x: Math.max(0, Math.min(root.width - width, tick - width / 2))
            y: Spec.hoursTop
            text: Dates.two(modelData)
        }
    }

    Item {
        y: Spec.nextTop
        width: parent.width
        height: Livery.sizeHeightDefault

        Mono {
            anchors.verticalCenter: parent.verticalCenter
            text: "next up"
        }
        Words {
            x: Spec.nextLabel
            anchors.verticalCenter: parent.verticalCenter
            color: Dark.textTertiary
            text: "nothing next"
            visible: !Agenda.next
        }
        Row {
            x: Spec.nextLabel
            anchors.verticalCenter: parent.verticalCenter
            spacing: Kit.Spec.fieldGap
            visible: Agenda.next !== null

            Point {
                anchors.verticalCenter: parent.verticalCenter
                flag: Agenda.next?.kind === "invite" ? Dark.signalAsk : Dark.textTertiary
            }
            Mono {
                anchors.verticalCenter: parent.verticalCenter
                color: Agenda.next?.kind === "invite" ? Dark.signalAsk : Dark.textPrimary
                text: Agenda.next ? Agenda.time(Agenda.next.start) : ""
            }
            Words {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, root.width / 2)
                elide: Text.ElideRight
                text: Agenda.next?.title ?? ""
            }
        }
        Words {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeCaptionPointer
            color: Dark.textTertiary
            text: Agenda.next ? Agenda.until(Agenda.next.start) : ""
        }
    }

    Row {
        y: Spec.actionsTop
        spacing: Livery.spaceIconLabel

        Button {
            text: "screenshot"
            key: "s"
            enabled: root.offers("screenshot")
            onClicked: root.go("screenshot")
        }
        // each lights up when the phase that builds it lands
        Button { text: "record"; key: "r"; enabled: false }
        Button { text: "clipboard"; key: "v"; enabled: root.offers("clipboard"); onClicked: root.go("clipboard") }
        Button { text: "settings"; key: ","; enabled: root.offers("settings"); onClicked: root.go("settings") }
    }
}
