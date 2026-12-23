import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.services
import qs.center

// Today, hour by hour, from a little before now. It scrolls through the whole day.
Tile {
    id: root

    readonly property var events: Agenda.on(0)
    readonly property var whole: events.filter(e => e.allDay || e.unsure)
    // Those with a time, each with its column among the ones it meets.
    readonly property var timed: {
        const out = [];
        let group = [], until = 0;
        const close = () => {
            const columns = Math.max(0, ...group.map(g => g.column + 1));
            group.forEach(g => g.columns = columns);
            out.push(...group);
            group = [];
        };
        for (const e of events.filter(e => !e.allDay && !e.unsure)) {
            // what began yesterday starts at the top, and what ends tomorrow at the bottom
            const from = Math.max(0, (e.start - Agenda.today) / 3600000);
            const to = Math.max(from + (Spec.dayShort + Spec.dayInset) / Spec.hour, Math.min(24, (e.end - Agenda.today) / 3600000));
            if (from >= until)
                close();
            let column = 0;
            while (group.some(g => g.column === column && g.to > from))
                column++;
            group.push({ event: e, from, to, column, columns: 1 });
            until = Math.max(until, to);
        }
        close();
        return out;
    }

    function title(e: var): string {
        return Privacy.hides("calendar") ? "An event" : e.title;
    }
    function rest(): void {
        scroll.contentY = Math.max(0, Math.min(scroll.contentHeight - scroll.height, (Math.floor(Agenda.hours) - 1) * Spec.hour));
    }
    onVisibleChanged: if (visible) rest()

    Label {
        x: Spec.padding
        y: Spec.padding
        type: Livery.typeSectionPointer
        text: "Today"
    }
    Label {
        anchors.right: parent.right
        anchors.rightMargin: Spec.padding
        y: Spec.padding + Spec.levelGap
        color: Livery.textSecondary
        text: root.events.length === 0 ? Agenda.why || "No events"
            : root.events.length === 1 ? "1 event" : `${root.events.length} events`
    }
    Column {
        id: all
        x: Spec.padding
        y: Spec.dayTop
        width: parent.width - 2 * x
        spacing: Spec.partGap

        Repeater {
            model: root.whole.slice(0, Spec.dayWholes)

            Rectangle {
                required property var modelData
                width: all.width
                height: Spec.dayWhole
                radius: Livery.radiusControlS
                color: Livery.bgHover

                Label {
                    x: Livery.spaceControls
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 2 * x
                    elide: Text.ElideRight
                    text: root.title(parent.modelData)
                }
            }
        }
    }

    ScrollArea {
        id: scroll
        y: Spec.dayTop + (all.height > 0 ? all.height + Spec.partTop : 0)
        width: parent.width
        height: parent.height - y - Livery.spaceControls
        contentHeight: 24 * Spec.hour + 2 * Spec.dayLead
        clip: true
        Component.onCompleted: root.rest()
        onHeightChanged: root.rest()

        Repeater {
            model: 25

            Item {
                id: hour
                required property int index
                y: Spec.dayLead + index * Spec.hour
                width: scroll.width

                When {
                    x: Spec.padding
                    y: -height / 2
                    text: Dates.twelve ? `${hour.index % 12 || 12}${hour.index % 24 < 12 ? "am" : "pm"}` : Dates.two(hour.index % 24)
                    // the word "Now" is in its place
                    visible: Math.abs(Agenda.hours - hour.index) * Spec.hour > height
                }
                Rectangle {
                    x: Spec.dayHours
                    width: parent.width - x - Spec.padding
                    height: Kit.Spec.line
                    color: Livery.lineDefault
                }
            }
        }
        Repeater {
            model: root.timed

            Rectangle {
                id: block
                required property var modelData
                readonly property real room: scroll.width - Spec.dayEvents - Spec.padding
                readonly property real part: (room - (modelData.columns - 1) * Spec.partGap) / modelData.columns

                x: Spec.dayEvents + modelData.column * (part + Spec.partGap)
                y: Spec.dayLead + modelData.from * Spec.hour + Spec.dayInset
                width: part
                height: (modelData.to - modelData.from) * Spec.hour - 2 * Spec.dayInset + Kit.Spec.line
                radius: Math.min(Livery.radiusControl, height / 2)
                color: Livery.bgHover

                Label {
                    x: Livery.spaceControls
                    anchors.verticalCenter: parent.verticalCenter
                    width: (time.visible ? time.x : parent.width) - x - Livery.spaceIconLabel
                    elide: Text.ElideRight
                    type: Livery.typeTitlePointer
                    text: root.title(block.modelData.event)
                }
                When {
                    id: time
                    anchors.right: parent.right
                    anchors.rightMargin: Livery.spaceControls
                    anchors.verticalCenter: parent.verticalCenter
                    text: Dates.time(block.modelData.event.start)
                    visible: block.modelData.columns < 2
                }
            }
        }

        Item {
            y: Spec.dayLead + Agenda.hours * Spec.hour
            width: parent.width

            Rectangle {
                x: Spec.dayHours
                y: -height / 2
                width: parent.width - x - Spec.padding
                height: Spec.dayLine
                color: Livery.textPrimary
            }
            Rectangle {
                x: Spec.dayHours - width / 2
                y: -height / 2
                width: Spec.dayPoint
                height: Spec.dayPoint
                radius: height / 2
                color: Livery.textPrimary
            }
            Label {
                x: Livery.spaceIconLabel
                y: -height / 2
                type: Livery.typeCaptionPointer
                font.weight: Spec.partWeight
                text: "Now"
            }
        }
    }
}
