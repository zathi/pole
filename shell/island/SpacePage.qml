import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.services
import qs.island

// Your space: the day, what comes next, and four things to do.
Item {
    id: root

    Column {
        spacing: Spec.dateGap

        Words {
            color: Dark.textSecondary
            text: `${Agenda.weekdays[Agenda.today.getDay()]} ${Agenda.today.getDate()} ${Dates.months[Agenda.today.getMonth()]}`
        }
        Clock { type: Livery.typeDisplayMPointer }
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
                text: !Agenda.next ? "" : Privacy.hides("calendar") ? "an event" : Agenda.next.title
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
            enabled: Actions.offers("screenshot")
            onClicked: Actions.go("screenshot")
        }
        // each lights up when the phase that builds it lands
        Button { text: "record"; key: "r"; enabled: Actions.offers("record"); onClicked: Actions.go("record") }
        Button { text: "clipboard"; key: "v"; enabled: Actions.offers("clipboard"); onClicked: Actions.go("clipboard") }
        Button { text: "settings"; key: ","; enabled: Actions.offers("settings"); onClicked: Actions.go("settings") }
    }
}
