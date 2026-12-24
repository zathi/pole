import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.services
import qs.panels

// A month, and under it the day you point it at with the hours of today. Arrows move
// days, pgup and pgdn months, home comes back to today.
Sheet {
    id: root

    readonly property date today: clock.date
    property date at: new Date()
    readonly property bool isToday: Dates.same(at, today)
    // the first day of the week the month starts in
    readonly property date start: Dates.week(new Date(at.getFullYear(), at.getMonth(), 1))
    readonly property int weeks: {
        const last = new Date(at.getFullYear(), at.getMonth() + 1, 0);
        return Math.ceil((Math.round((last - start) / 864e5) + 1) / 7);
    }
    readonly property var events: on(at)

    function on(day: date): var {
        const midnight = by => new Date(day.getFullYear(), day.getMonth(), day.getDate() + by);
        return Agenda.between(midnight(0), midnight(1));
    }
    function day(by: int): void {
        at = new Date(at.getFullYear(), at.getMonth(), at.getDate() + by);
    }
    // the same day, or the last one that month has
    function month(by: int): void {
        const last = new Date(at.getFullYear(), at.getMonth() + by + 1, 0).getDate();
        at = new Date(at.getFullYear(), at.getMonth() + by, Math.min(at.getDate(), last));
    }

    edge: Qt.TopEdge
    width: Spec.width
    height: whole.height
    onOpenChanged: {
        if (!open)
            return;
        at = new Date();
        grid.forceActiveFocus();
    }
    Keys.onEscapePressed: Shared.hide("calendar")

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    component Arrow: Control {
        id: arrow
        property string icon
        property string tip
        property string tipKey

        implicitWidth: Spec.monthArrow
        implicitHeight: Spec.monthArrow
        radius: height / 2
        Accessible.role: Accessible.Button
        Accessible.name: tip

        IconWell {
            id: well
            size: Spec.monthArrow
            iconSize: Kit.Spec.iconSmall
            icon: arrow.icon

            Binding on color {
                value: Livery.theme === "light" || Livery.theme === "high-contrast" ? Livery.lineDefault : Livery.bgHover
                when: arrow.hovered
            }
        }
        Tooltip {
            text: arrow.tip
            key: arrow.tipKey
            wanted: arrow.hovered || arrow.ringed
        }
    }
    // one of the two, with what is in it from the top
    component Part: TileSurface {
        default property alias rows: inside.data

        width: parent.width
        height: inside.height + 2 * Livery.spacePanel

        Column {
            id: inside
            x: Livery.spacePanel
            y: Livery.spacePanel
            width: parent.width - 2 * x
            spacing: Livery.spaceControls
        }
    }

    Column {
        id: whole
        width: parent.width
        spacing: Spec.gap

        Part {
            Item {
                width: parent.width
                height: title.height

                Row {
                    id: title
                    spacing: Livery.spaceIconLabel

                    Label {
                        grow: 1 // large already, and the arrows need the room
                        type: Livery.typeDisplaySPointer
                        text: Dates.months[root.at.getMonth()]
                    }
                    Label {
                        grow: 1 // large already, and the arrows need the room
                        type: Livery.typeDisplaySPointer
                        color: Livery.textTertiary
                        text: root.at.getFullYear()
                    }
                }
                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Livery.spaceChip

                    Arrow { icon: "previous"; tip: "Earlier"; tipKey: "PgUp"; onClicked: root.month(-1) }
                    Arrow { icon: "next"; tip: "Later"; tipKey: "PgDn"; onClicked: root.month(1) }
                }
            }

            Grid {
                id: grid
                readonly property real cell: width / columns
                readonly property bool ringed: activeFocus && Modality.keys
                width: parent.width
                columns: Dates.numbered ? 8 : 7
                rowSpacing: Spec.dayGap
                activeFocusOnTab: true

                Keys.onPressed: event => {
                    Modality.keys = true;
                    const act = {
                        [Qt.Key_Left]: () => root.day(-1),
                        [Qt.Key_Right]: () => root.day(1),
                        [Qt.Key_Up]: () => root.day(-7),
                        [Qt.Key_Down]: () => root.day(7),
                        [Qt.Key_PageUp]: () => root.month(-1),
                        [Qt.Key_PageDown]: () => root.month(1),
                        [Qt.Key_Home]: () => root.at = new Date()
                    };
                    if (!act[event.key])
                        return;
                    act[event.key]();
                    event.accepted = true;
                }

                Repeater {
                    model: [...(Dates.numbered ? [""] : []), ...Dates.days]

                    Label {
                        required property string modelData
                        width: grid.cell
                        height: Kit.Spec.calendarHead
                        horizontalAlignment: Text.AlignHCenter
                        color: Livery.textTertiary
                        text: modelData
                    }
                }
                Repeater {
                    model: root.weeks * grid.columns

                    Control {
                        id: cell

                        required property int index
                        readonly property int column: index % grid.columns - (Dates.numbered ? 1 : 0) // -1 has the number of the week
                        readonly property bool number: column < 0
                        readonly property date day: new Date(root.start.getFullYear(), root.start.getMonth(),
                            root.start.getDate() + Math.floor(index / grid.columns) * 7 + Math.max(0, column))
                        readonly property bool now: !number && Dates.same(day, root.today)
                        readonly property bool picked: !number && Dates.same(day, root.at)
                        readonly property bool outside: day.getMonth() !== root.at.getMonth()
                        readonly property var events: number ? [] : root.on(day)

                        implicitWidth: grid.cell
                        implicitHeight: Spec.dayHeight
                        radius: height / 2
                        focusItem: grid
                        focused: false
                        interactive: !number
                        Accessible.role: number ? Accessible.StaticText : Accessible.Button
                        Accessible.name: number ? `Week ${Dates.number(week)}` : Dates.write(day, false)
                        // the week is counted by its Thursday, whatever day it starts on
                        readonly property date week: new Date(day.getFullYear(), day.getMonth(), day.getDate() + (4 - Dates.first))
                        onClicked: root.at = day

                        RowMark {
                            id: circle
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Spec.dayCircle
                            height: Spec.dayCircle
                            radius: height / 2
                            color: cell.now ? Livery.bgInverse : cell.picked || cell.hovered ? Livery.bgHover : "transparent"

                            FocusRing {
                                on: grid.ringed && cell.picked
                                around: circle.radius
                            }
                        }
                        Label {
                            anchors.centerIn: circle
                            font.weight: cell.now ? Kit.Spec.partWeight : type.weight
                            color: cell.now ? Livery.textInverse : cell.outside ? Livery.textDisabled : Livery.textPrimary
                            text: cell.day.getDate()
                            visible: !cell.number
                        }
                        SmallLabel {
                            anchors.centerIn: circle
                            text: Dates.number(cell.week)
                            visible: cell.number
                        }
                        Point {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: parent.height - height - Spec.dayGap // clear of the focus ring
                            implicitWidth: Spec.dayDot
                            implicitHeight: Spec.dayDot
                            flag: cell.events.some(e => e.kind === "invite") ? Livery.signalAsk : Livery.textTertiary
                            visible: cell.events.length > 0
                        }
                    }
                }
            }
        }
        Part {
            Item {
                width: parent.width
                height: named.height

                Label {
                    id: named
                    type: Livery.typeSectionPointer
                    text: `${Agenda.weekdays[root.at.getDay()]} ${root.at.getDate()}`
                }
                Label {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    color: Livery.textTertiary
                    text: "Today"
                    visible: root.isToday
                }
            }
            Label {
                type: Livery.typeBodyPointer
                color: Livery.textTertiary
                text: Agenda.available ? "Nothing" : Agenda.why
                visible: root.events.length === 0
            }
            Repeater {
                model: root.events.slice(0, Spec.agendaRows)

                Item {
                    id: event
                    required property var modelData
                    readonly property bool invite: modelData.kind === "invite"

                    width: parent.width
                    height: name.height

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        type: Livery.typeLabelPointer
                        font.pixelSize: Kit.Spec.monoField * grow
                        font.letterSpacing: 0
                        color: event.invite ? Livery.signalAsk : Livery.textTertiary
                        text: event.modelData.allDay ? "All day" : event.modelData.unsure ? "?"
                            : Dates.time(event.modelData.start)
                    }
                    Label {
                        id: name
                        x: Spec.time
                        width: parent.width - x
                        elide: Text.ElideRight
                        font.weight: event.modelData.kind === "important" ? Kit.Spec.partWeight : type.weight
                        text: Privacy.hides("calendar") ? "An event" : event.modelData.title
                    }
                }
            }
            Label {
                type: Livery.typeBodyPointer
                color: Livery.textTertiary
                text: `${root.events.length - Spec.agendaRows} more`
                visible: root.events.length > Spec.agendaRows
            }
            Ruler {
                width: parent.width
                to: root.isToday ? root.today.getHours() + root.today.getMinutes() / 60 : 0
            }
        }
    }
}
