import QtQuick
import qs

// A day, with or without a time. Type it, or pick it: down opens the calendar.
Field {
    id: root

    property var date: new Date()
    property bool time: true

    signal chosen(var date)

    mono: true
    text: Dates.write(date, time)
    rule: text => Dates.read(text, time) ? "" : time ? "Write it like 18 Dec 2026 · 09:30" : "Write it like 18 Dec 2026"
    onEdited: {
        const d = Dates.read(text, time);
        if (d)
            chosen(d);
    }
    onDateChanged: if (!input.activeFocus) text = Dates.write(date, time)
    Keys.onDownPressed: calendar.open()

    Control {
        id: opener
        anchors.verticalCenter: parent?.verticalCenter
        implicitWidth: Spec.icon
        implicitHeight: Spec.icon
        activeFocusOnTab: false
        focusItem: root.input
        onClicked: calendar.open()

        Icon {
            name: "calendar"
            color: opener.hovered ? root.look.textPrimary : root.look.textTertiary
        }
    }

    Popover {
        id: calendar
        parent: root
        padding: Spec.calendarPadding
        onAboutToShow: days.at = root.date

        contentItem: Calendar {
            id: days
            focus: true
            picked: root.date
            onChosen: day => {
                const d = new Date(day.getFullYear(), day.getMonth(), day.getDate(), root.date.getHours(), root.date.getMinutes());
                root.text = Dates.write(d, root.time);
                root.verify();
                root.chosen(d);
                calendar.close();
            }
            Keys.onTabPressed: calendar.close()
        }
    }
}
