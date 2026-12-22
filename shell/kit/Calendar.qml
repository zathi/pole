import QtQuick
import Quickshell
import qs

// A month to pick a day from. Arrows move days, PgUp and PgDn months. Today is
// outlined, never filled.
Item {
    id: root

    readonly property var look: Look.of(QsWindow.window)

    property var picked: new Date()
    property var today: new Date()
    property var at: picked // the day the keyboard is on
    readonly property bool ringed: activeFocus && Modality.keys
    // Monday of the week the month starts in
    readonly property var start: {
        const first = new Date(at.getFullYear(), at.getMonth(), 1);
        return new Date(at.getFullYear(), at.getMonth(), 1 - (first.getDay() + 6) % 7);
    }
    readonly property int weeks: {
        const last = new Date(at.getFullYear(), at.getMonth() + 1, 0);
        return Math.ceil((Math.round((last - start) / 864e5) + 1) / 7);
    }

    signal chosen(var day)

    function day(by: int): void {
        at = new Date(at.getFullYear(), at.getMonth(), at.getDate() + by);
    }

    // the same day, or the last one the month has
    function month(by: int): void {
        const last = new Date(at.getFullYear(), at.getMonth() + by + 1, 0).getDate();
        at = new Date(at.getFullYear(), at.getMonth() + by, Math.min(at.getDate(), last));
    }

    implicitWidth: Spec.calendarWidth
    implicitHeight: column.implicitHeight
    activeFocusOnTab: true

    Keys.onPressed: event => {
        Modality.keys = true;
        const act = {
            [Qt.Key_Left]: () => day(-1),
            [Qt.Key_Right]: () => day(1),
            [Qt.Key_Up]: () => day(-7),
            [Qt.Key_Down]: () => day(7),
            [Qt.Key_PageUp]: () => month(-1),
            [Qt.Key_PageDown]: () => month(1),
            [Qt.Key_Return]: () => chosen(at),
            [Qt.Key_Enter]: () => chosen(at),
            [Qt.Key_Space]: () => chosen(at)
        };
        if (!act[event.key])
            return;
        act[event.key]();
        event.accepted = true;
    }

    Column {
        id: column
        width: parent.width
        spacing: Spec.fieldLabelGap

        Item {
            width: parent.width
            height: Livery.sizeHeightDense

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: `${Dates.months[root.at.getMonth()]} ${root.at.getFullYear()}`
            }
            Row {
                anchors.right: parent.right
                spacing: Spec.calendarGap

                Repeater {
                    model: [{ by: -1, icon: "previous", tip: "earlier" }, { by: 1, icon: "next", tip: "later" }]

                    Button {
                        required property var modelData
                        focusItem: root // PgUp and PgDn do this
                        focused: false
                        size: Livery.sizeHeightDense
                        icon: modelData.icon
                        iconSize: Spec.iconSmall
                        tip: modelData.tip
                        onClicked: root.month(modelData.by)
                    }
                }
            }
        }

        Grid {
            id: grid
            readonly property real cell: (width - 6 * Spec.calendarGap) / 7
            width: parent.width
            columns: 7
            spacing: Spec.calendarGap

            Repeater {
                model: Dates.days

                Label {
                    required property string modelData
                    width: grid.cell
                    height: Spec.calendarHead
                    horizontalAlignment: Text.AlignHCenter
                    type: Livery.typeLabelPointer
                    font.pixelSize: Spec.labelSmall
                    font.letterSpacing: 0
                    color: root.look.textTertiary
                    text: modelData
                }
            }
            Repeater {
                model: root.weeks * 7

                Control {
                    id: cell

                    required property int index
                    readonly property var date: new Date(root.start.getFullYear(), root.start.getMonth(), root.start.getDate() + index)
                    readonly property bool chosen: Dates.same(date, root.picked)
                    readonly property bool outside: date.getMonth() !== root.at.getMonth()

                    implicitWidth: grid.cell
                    implicitHeight: Livery.sizeHeightDense
                    radius: Livery.radiusControlS
                    focusItem: root
                    focused: root.ringed && Dates.same(date, root.at)
                    Accessible.name: Dates.write(date, false)
                    onClicked: {
                        root.at = date;
                        root.chosen(date);
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: cell.radius
                        color: cell.chosen ? root.look.bgInverse : cell.surface("transparent")
                        border.width: Dates.same(cell.date, root.today) && !cell.chosen ? Spec.line : 0
                        border.color: root.look.textDisabled
                    }
                    Label {
                        anchors.centerIn: parent
                        type: Livery.typeLabelPointer
                        font.letterSpacing: 0
                        font.weight: cell.chosen ? Spec.partWeight : type.weight
                        color: cell.chosen ? root.look.textInverse : cell.outside ? root.look.textDisabled
                            : cell.hovered || cell.held || cell.ringed ? root.look.textPrimary : root.look.textBody
                        text: cell.date.getDate()
                    }
                }
            }
        }
    }
}
