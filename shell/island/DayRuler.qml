import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.island

// Today as 24 ticks, lit up to now, with what is on it: blue for an invite, a
// taller tick for something important, a line for a focus block, smoke for the rest.
Item {
    id: root

    implicitHeight: Kit.Spec.tickMajor

    // the day under each px: the first tick is 0:00 and the last one 23:00
    function at(d: date): real {
        const from = Agenda.today;
        const h = d <= from ? 0 : d >= Agenda.day(1) ? 24 : d.getHours() + d.getMinutes() / 60;
        return Math.min(width, h * (width - Kit.Spec.tickWidth) / 23);
    }

    Ruler {
        width: parent.width
        to: Agenda.hours
        lit: Livery.textPrimary
        unlit: Livery.lineDefault
    }
    Repeater {
        model: Agenda.on(0).filter(e => !e.allDay && !e.unsure)

        Rectangle {
            required property var modelData
            readonly property bool block: modelData.kind === "focus"

            x: Math.min(root.at(modelData.start), root.width - width)
            y: block ? root.height + Spec.markLineGap : root.height - height
            width: block ? Math.max(Kit.Spec.tickWidth, root.at(modelData.end) - root.at(modelData.start)) : Kit.Spec.tickWidth
            height: block ? Spec.markLine : modelData.kind === "important" ? Spec.markTall : Kit.Spec.tickMajor
            radius: Kit.Spec.tickRadius
            color: modelData.kind === "invite" ? Livery.signalAsk
                : modelData.kind === "" ? Livery.textTertiary : Livery.textPrimary
        }
    }
}
