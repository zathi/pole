import QtQuick
import qs

// The rows of a menu, one tab stop. Each entry of the model is a name, or
// { text, icon, shortcut, danger, disabled, separator }. What can't be undone
// goes last, after a separator.
Roving {
    id: root

    property var model: []
    property int current: -1 // the value in force, in a select
    property string empty: "Nothing here"

    signal chosen(int index)

    // open on the current item, or on the first
    function reset(): void {
        index = 0;
        if (current >= 0)
            index = current;
        else if (count > 0 && !usable(0))
            go(1, 1);
        follow();
    }

    function follow(): void {
        const row = rows.itemAt(index);
        if (row)
            scroll.show(row);
    }

    count: model.length
    horizontal: false
    vertical: true
    usable: i => !model[i].separator && !model[i].disabled
    implicitWidth: Math.max(Spec.menuWidth, column.implicitWidth)
    implicitHeight: Math.min(count > 0 ? column.implicitHeight : nothing.implicitHeight,
        Spec.menuVisible * (Livery.sizeHeightDefault + Spec.menuGap) - Spec.menuGap)
    onMoved: follow()
    onPicked: i => { if (count > 0 && usable(i)) chosen(i); }

    ScrollArea {
        id: scroll
        anchors.fill: parent
        contentHeight: column.implicitHeight
        clip: interactive

        Column {
            id: column
            width: scroll.width
            spacing: Spec.menuGap

            Repeater {
                id: rows
                model: root.model

                Item {
                    id: slot

                    required property int index
                    required property var modelData
                    readonly property bool line: modelData.separator ?? false

                    width: column.width
                    implicitWidth: line ? 0 : entry.implicitWidth
                    implicitHeight: line ? 2 * Spec.menuSeparator + Spec.line : entry.implicitHeight

                    Rectangle {
                        x: Spec.menuPadding
                        width: parent.width - 2 * x
                        height: Spec.line
                        anchors.verticalCenter: parent.verticalCenter
                        color: root.look.lineSubtle
                        visible: slot.line
                    }
                    Entry {
                        id: entry
                        width: parent.width
                        visible: !slot.line
                        enabled: !(slot.modelData.disabled ?? false)
                        focusItem: root
                        focused: root.ringed && slot.index === root.index
                        text: slot.modelData.text ?? (typeof slot.modelData === "string" ? slot.modelData : "")
                        icon: slot.modelData.icon ?? ""
                        shortcut: slot.modelData.shortcut ?? []
                        danger: slot.modelData.danger ?? false
                        selected: slot.index === root.current
                        pointFirst: true
                        onClicked: root.chosen(slot.index)
                    }
                }
            }
        }
    }

    Label {
        id: nothing
        x: Spec.menuItemPadding
        height: implicitHeight
        type: Livery.typeCaptionPointer
        color: root.look.textTertiary
        text: root.empty
        visible: root.count === 0
    }
}
