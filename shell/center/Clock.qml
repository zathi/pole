import QtQuick
import qs
import qs.kit
import qs.services
import qs.center

// The time and the date: the hours over the minutes in a square, on one line elsewhere.
Tile {
    id: root

    readonly property bool stacked: height >= width
    readonly property string half: Dates.half(Agenda.now, Dates.twelve).trim()
    readonly property list<string> digits: Dates.digits(Agenda.now, Dates.twelve).split(":")

    component Digits: Label {
        height: lineHeight // its own is taller than its line
        verticalAlignment: Text.AlignVCenter
        type: Livery.typeDisplayLPointer
        font.features: ({ tnum: 1 })
    }

    Column {
        x: Spec.padding
        y: Spec.padding
        visible: root.stacked

        Label {
            type: Livery.typeSectionPointer
            text: Agenda.weekdays[Agenda.now.getDay()]
        }
        Label {
            type: Livery.typeCaptionTouch
            color: Livery.textSecondary
            text: `${Agenda.now.getDate()} ${Dates.months[Agenda.now.getMonth()]}`
        }
    }
    Column {
        x: Spec.clockLeft
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Spec.clockBottom
        visible: root.stacked

        Digits { text: root.digits[0]; lineHeight: Spec.clockStacked }
        Row {
            spacing: Livery.spaceIconLabel

            Digits { text: root.digits[1]; lineHeight: Spec.clockStacked; color: Livery.textSecondary }
            Label {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Spec.clockBottom
                type: Livery.typeSectionPointer
                color: Livery.textSecondary
                text: root.half
            }
        }
    }

    Label {
        x: Spec.padding
        y: Spec.padding
        type: Livery.typeCaptionTouch
        color: Livery.textSecondary
        text: `${Agenda.weekdays[Agenda.now.getDay()]}, ${Agenda.now.getDate()} ${Dates.months[Agenda.now.getMonth()]}`
        visible: !root.stacked
    }
    Row {
        x: Spec.clockLeft
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Spec.clockWideBottom
        spacing: Livery.spaceIconLabel
        visible: !root.stacked

        Digits { text: root.digits.join(":"); lineHeight: Spec.clockWideLine }
        Label {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Spec.clockBottom
            type: Livery.typeSectionPointer
            color: Livery.textSecondary
            text: root.half
        }
    }
}
