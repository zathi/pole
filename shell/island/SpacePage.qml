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

    Words {
        color: Livery.textSecondary
        text: `${Agenda.weekdays[Agenda.today.getDay()]} ${Agenda.today.getDate()} ${Dates.months[Agenda.today.getMonth()]}`
    }
    Clock {
        id: time
        y: Spec.timeTop
        type: Livery.typeDisplayLPointer
        after: Livery.typeSectionPointer
    }

    Rectangle {
        id: next
        readonly property bool invite: Agenda.next?.kind === "invite"

        anchors.right: parent.right
        y: time.y + time.height - height
        width: Spec.next
        height: said.height + 2 * Spec.nextPadding
        radius: Livery.radiusCard
        color: Livery.bgControl

        Column {
            id: said
            x: Spec.nextSide
            y: Spec.nextPadding
            width: parent.width - 2 * x
            opacity: Agenda.next ? 1 : 0 // with nothing next it keeps its size

            Words {
                width: parent.width
                elide: Text.ElideRight
                color: Livery.textSecondary
                text: Agenda.next ? Agenda.until(Agenda.next.start) : " "
            }
            Words {
                width: parent.width
                elide: Text.ElideRight
                type: Livery.typeSectionPointer
                text: !Agenda.next ? " " : Privacy.hides("calendar") ? "An event" : Agenda.next.title
            }
            Words {
                width: parent.width
                elide: Text.ElideRight
                color: next.invite ? Livery.signalAsk : Livery.textSecondary
                text: Agenda.next ? `${Agenda.time(Agenda.next.start)} to ${Agenda.time(Agenda.next.end)}` : " "
            }
        }
        Words {
            x: Spec.nextSide
            anchors.verticalCenter: parent.verticalCenter
            color: Livery.textTertiary
            text: "Nothing next"
            visible: !Agenda.next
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

    Row {
        id: actions
        y: Spec.actionsTop
        spacing: Livery.spaceIconLabel

        component Do: Action { width: (root.width - 3 * actions.spacing) / 4 }

        Do { opens: "screenshot"; glyph: "screenshot"; name: "Screenshot"; key: "S" }
        // each lights up when the phase that builds it lands
        Do { opens: "record"; glyph: "camera"; name: "Record"; key: "R" }
        Do { opens: "clipboard"; glyph: "clipboard"; name: "Clipboard"; key: "V" }
        Do { opens: "settings"; glyph: "settings"; name: "Settings"; key: "," }
    }
}
