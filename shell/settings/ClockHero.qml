import QtQuick
import Quickshell
import qs
import qs.kit
import qs.settings

// The time and this month, written as you chose.
Hero {
    id: root

    readonly property var view: Draft.view
    readonly property int first: view.weekStart === "sunday" ? 0 : 1
    readonly property int columns: view.weekNumbers ? 8 : 7
    readonly property var now: clock.date
    readonly property var start: {
        const one = new Date(now.getFullYear(), now.getMonth(), 1);
        return new Date(now.getFullYear(), now.getMonth(), 1 - (one.getDay() - first + 7) % 7);
    }
    readonly property int weeks: {
        const last = new Date(now.getFullYear(), now.getMonth() + 1, 0);
        return Math.ceil((Math.round((last - start) / 864e5) + 1) / 7);
    }

    title: Dates.hour(now, view.clock === "12")
    size: width < Spec.sampleLeast ? Spec.heroName : view.clock === "12" ? Spec.heroName : Spec.heroValue
    rise: Spec.heroValueRise
    label: `${["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"][now.getDay()]} ${Dates.write(now, false)}`
    caption: view.calendars.length === 1 ? "1 calendar folder" : `${view.calendars.length} calendar folders`

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    front: Grid {
        id: month
        readonly property int tall: Math.floor((Spec.hero - 2 * Spec.heroPadding) / 7)

        anchors.right: parent?.right
        anchors.rightMargin: Spec.heroPadding
        y: Spec.heroPadding
        columns: root.columns
        opacity: root.rest
        visible: opacity > 0 && root.width >= Spec.sampleLeast

        component Day: Label {
            width: Spec.monthDay
            height: month.tall
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            type: Livery.typeLabelPointer
            font.letterSpacing: 0
            color: Livery.textTertiary
        }
        Repeater {
            model: [...(root.view.weekNumbers ? [""] : []), ...[0, 1, 2, 3, 4, 5, 6].map(i => ["s", "m", "t", "w", "t", "f", "s"][(root.first + i) % 7])]
            Day { required property string modelData; text: modelData }
        }
        Repeater {
            model: root.weeks * root.columns

            Day {
                id: day

                required property int index
                readonly property int column: index % root.columns - (root.view.weekNumbers ? 1 : 0)
                readonly property var date: new Date(root.start.getFullYear(), root.start.getMonth(),
                    root.start.getDate() + Math.floor(index / root.columns) * 7 + Math.max(0, column))
                readonly property bool today: column >= 0 && Dates.same(date, root.now)

                color: column < 0 ? Livery.textTertiary : today ? Livery.textInverse : date.getMonth() === root.now.getMonth() ? Livery.textPrimary : Livery.textDisabled
                text: column < 0 ? Dates.number(new Date(date.getFullYear(), date.getMonth(), date.getDate() + 4 - root.first)) : date.getDate()

                Rectangle {
                    z: -1
                    anchors.centerIn: parent
                    width: month.tall
                    height: width
                    radius: width / 2
                    color: Livery.bgInverse
                    visible: day.today
                }
            }
        }
    }
}
