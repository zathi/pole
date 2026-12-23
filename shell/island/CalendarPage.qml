import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.services
import qs.island

// Today and the next six days, a row each.
Item {
    id: root

    EmptyState {
        anchors.centerIn: parent
        text: Agenda.why
        visible: !Agenda.available
    }
    Rectangle {
        width: parent.width
        height: Spec.days * Spec.dayRow
        radius: Kit.Spec.groupRadius
        color: Livery.bgGroup
        visible: Agenda.available

        Repeater {
            model: Spec.days

            Item {
                id: row
                required property int index
                readonly property date day: Agenda.day(index)
                readonly property var events: Agenda.on(index)

                y: index * Spec.dayRow
                width: parent.width
                height: Spec.dayRow

                Rectangle {
                    width: parent.width
                    height: Kit.Spec.line
                    color: Livery.lineSubtle
                    visible: row.index > 0
                }
                Mono {
                    x: Livery.spacePanel
                    anchors.verticalCenter: parent.verticalCenter
                    color: row.index === 0 ? Livery.textPrimary : Livery.textTertiary
                    text: row.index === 0 ? "today" : `${Agenda.weekdays[row.day.getDay()].slice(0, 3)} ${row.day.getDate()}`
                }
                Row {
                    id: line
                    x: Livery.spacePanel + Spec.dayLabel
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Livery.spacePanel

                    readonly property real room: row.width - x - Livery.spacePanel
                    // two fit; the rest is a number
                    readonly property var some: row.events.slice(0, 2)
                    readonly property int more: row.events.length - some.length

                    Repeater {
                        model: line.some

                        Row {
                            id: event
                            required property var modelData
                            readonly property bool invite: modelData.kind === "invite"

                            spacing: Livery.spaceIconLabel

                            Mono {
                                id: at
                                color: event.invite ? Livery.signalAsk : Livery.textTertiary
                                text: event.modelData.allDay ? "all day" : event.modelData.unsure ? "unknown time zone" : Agenda.time(event.modelData.start)
                            }
                            Mono {
                                width: Math.min(implicitWidth, (line.room - (line.more > 0 ? Livery.spaceSection : 0))
                                    / line.some.length - at.width - Livery.spacePanel)
                                elide: Text.ElideRight
                                color: Livery.textPrimary
                                font.weight: event.modelData.kind === "important" ? Spec.clockWeight : type.weight
                                text: Privacy.hides("calendar") ? "an event" : event.modelData.title
                            }
                        }
                    }
                    Mono {
                        text: "+" + line.more
                        visible: line.more > 0
                    }
                    Mono {
                        color: Livery.textDisabled
                        text: "nothing"
                        visible: row.events.length === 0
                    }
                }
            }
        }
    }
}
