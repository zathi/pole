import QtQuick
import qs

// Rows of things. columns: { text, key, width, number, status }; a column with
// no width takes what is left. rows: one object each, a status value being
// { flag, text } or { progress, text }. It shows rows in the order given: sorting
// and selecting are asked for, not done. Up from the first row goes to the
// headers, where left and right change column and Enter sorts.
Roving {
    id: root

    property var columns: []
    property var rows: []
    property var selected: [] // indexes
    property string sortKey
    property bool descending: true
    property string empty: "Nothing here yet"
    property int heading: -1 // the header the keyboard is on, or -1 on the rows

    readonly property real free: {
        const fixed = columns.reduce((sum, c) => sum + (c.width ?? 0), 0);
        const open = columns.filter(c => !c.width).length;
        return (width - 2 * Spec.tablePadding - Spec.tableCheck - fixed) / Math.max(1, open);
    }

    signal sorted(string key)
    signal selecting(var indexes)
    signal opened(int index)

    function tick(i: int): void {
        selecting(selected.includes(i) ? selected.filter(n => n !== i) : selected.concat([i]));
    }

    function headKey(key: int): bool {
        if (heading < 0) {
            if (key !== Qt.Key_Up || index > 0 || columns.length === 0)
                return false;
            heading = Math.max(0, columns.findIndex(c => c.key === sortKey));
            return true;
        }
        if (key === Qt.Key_Left)
            heading = Math.max(0, heading - 1);
        else if (key === Qt.Key_Right)
            heading = Math.min(columns.length - 1, heading + 1);
        else if (key === Qt.Key_Home)
            heading = 0;
        else if (key === Qt.Key_End)
            heading = columns.length - 1;
        else if (key === Qt.Key_Return || key === Qt.Key_Enter || key === Qt.Key_Space)
            sorted(columns[heading].key);
        else if (key === Qt.Key_Down) {
            heading = -1;
            index = 0;
        } else
            return key === Qt.Key_Up;
        return true;
    }

    claim: headKey
    onActiveFocusChanged: if (!activeFocus) heading = -1
    count: rows.length
    horizontal: false
    vertical: true
    ticks: true
    implicitHeight: Spec.tableHead + Math.max(1, rows.length) * Spec.tableRow
    onTicked: i => tick(i)
    onPicked: i => opened(i)

    Rectangle {
        anchors.fill: parent
        radius: Spec.menuRadius
        color: root.look.bgGroup
    }

    Row {
        x: Spec.tablePadding
        height: Spec.tableHead

        Item {
            width: Spec.tableCheck
            height: parent.height

            Checkbox {
                anchors.verticalCenter: parent.verticalCenter
                small: true
                focusItem: root
                focused: false
                on: root.rows.length > 0 && root.selected.length === root.rows.length
                some: root.selected.length > 0 && !on
                onToggled: root.selecting(on ? [] : root.rows.map((_, i) => i))
            }
        }
        Repeater {
            model: root.columns

            Item {
                id: head

                required property int index
                required property var modelData
                readonly property bool ringed: root.ringed && index === root.heading
                readonly property bool sorting: modelData.key === root.sortKey

                width: modelData.width || root.free
                height: Spec.tableHead
                Accessible.role: Accessible.ColumnHeader
                Accessible.name: modelData.text

                FocusRing {
                    anchors.fill: title
                    around: Livery.radiusKey
                    on: head.ringed
                }
                Row {
                    id: title
                    x: head.modelData.number ? head.width - width - Spec.tableNumberGap : 0
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Spec.fieldLabelGap

                    SmallLabel {
                        anchors.verticalCenter: parent.verticalCenter
                        color: head.sorting || head.ringed || area.containsMouse ? root.look.textPrimary : root.look.textTertiary
                        text: head.modelData.text
                    }
                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: root.descending ? "sortDown" : "sortUp"
                        size: Spec.tableSortIcon
                        line: 2 * Spec.glyphLine
                        visible: head.sorting
                    }
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.heading = -1;
                        root.sorted(head.modelData.key);
                    }
                }
            }
        }
    }

    Repeater {
        model: root.rows

        Control {
            id: line

            required property int index
            required property var modelData
            readonly property bool ticked: root.selected.includes(index)

            y: Spec.tableHead + index * Spec.tableRow
            width: root.width
            height: Spec.tableRow
            radius: Livery.radiusControlS
            focusItem: root
            focused: root.ringed && root.heading < 0 && index === root.index
            z: ringed ? 1 : 0
            Accessible.role: Accessible.Row
            Accessible.name: modelData[root.columns[0]?.key] ?? ""
            Accessible.selected: ticked
            onClicked: {
                root.heading = -1;
                root.index = index;
                root.opened(index);
            }

            Rectangle {
                anchors.fill: parent
                topLeftRadius: 0
                bottomLeftRadius: line.index === root.rows.length - 1 ? Spec.menuRadius : 0
                bottomRightRadius: bottomLeftRadius
                color: line.ticked && !line.held ? root.look.bgHover : line.surface("transparent")
            }
            Rectangle {
                width: parent.width
                height: Spec.line
                color: root.look.lineSubtle
            }
            Row {
                x: Spec.tablePadding
                height: parent.height

                Item {
                    width: Spec.tableCheck
                    height: parent.height

                    Checkbox {
                        anchors.verticalCenter: parent.verticalCenter
                        small: true
                        focusItem: root
                        focused: false
                        on: line.ticked
                        onToggled: {
                            root.heading = -1;
                            root.index = line.index;
                            root.tick(line.index);
                        }
                    }
                }
                Repeater {
                    model: root.columns

                    Item {
                        id: cell

                        required property int index
                        required property var modelData
                        readonly property var value: line.modelData[modelData.key]
                        readonly property bool mono: modelData.number || modelData.mono || false

                        width: modelData.width || root.free
                        height: Spec.tableRow

                        Label {
                            width: parent.width - (cell.modelData.number ? Spec.tableNumberGap : Livery.spaceIconLabel)
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: cell.modelData.number ? Text.AlignRight : Text.AlignLeft
                            elide: Text.ElideRight
                            type: cell.mono ? Livery.typeLabelPointer : Livery.typeBodyPointer
                            font.pixelSize: (cell.mono ? Spec.monoField : type.size) * grow
                            font.letterSpacing: 0
                            color: !line.enabled ? root.look.textDisabled : cell.index === 0 ? root.look.textPrimary : root.look.textSecondary
                            text: cell.modelData.status ? "" : cell.value ?? ""
                            visible: !cell.modelData.status
                        }
                        Loader {
                            anchors.verticalCenter: parent.verticalCenter
                            active: cell.modelData.status ?? false
                            sourceComponent: cell.value?.progress !== undefined ? busy : steady
                        }
                        Component {
                            id: steady
                            Status {
                                flag: cell.value?.flag ?? root.look.signalOk
                                text: cell.value?.text ?? ""
                            }
                        }
                        Component {
                            id: busy
                            Row {
                                spacing: Livery.spaceIconLabel
                                Loading {
                                    anchors.verticalCenter: parent.verticalCenter
                                    implicitWidth: Spec.fileProgress
                                    value: cell.value?.progress ?? 0
                                }
                                Label {
                                    type: Livery.typeCaptionPointer
                                    color: root.look.textBody
                                    text: cell.value?.text ?? ""
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Label {
        y: Spec.tableHead
        width: parent.width
        height: Spec.tableRow
        horizontalAlignment: Text.AlignHCenter
        type: Livery.typeCaptionPointer
        color: root.look.textTertiary
        text: root.empty
        visible: root.rows.length === 0
    }
}
