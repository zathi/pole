import QtQuick
import qs

// Where to. Each entry is { text, icon, count } or { group: "library" }. A group
// with nothing in it hides. compact keeps the icons and names them in tooltips.
Roving {
    id: root

    property var model: []
    property int current: 0
    property bool compact: false

    signal chosen(int index)

    count: model.length
    horizontal: false
    vertical: true
    usable: i => model[i].group === undefined && !model[i].disabled
    implicitWidth: compact ? Livery.sizeHeightDefault : Spec.sidebarWidth
    implicitHeight: column.implicitHeight
    onCurrentChanged: index = current
    onPicked: i => { if (usable(i)) chosen(i); }
    Component.onCompleted: index = current

    Column {
        id: column
        width: parent.width
        spacing: Spec.sidebarGap

        Repeater {
            model: root.model

            Item {
                id: slot

                required property int index
                required property var modelData
                readonly property bool group: modelData.group !== undefined

                width: column.width
                implicitHeight: group ? title.implicitHeight + Livery.spaceControls : entry.implicitHeight
                visible: !group || (!root.compact && root.model[index + 1]?.text !== undefined)

                SmallLabel {
                    id: title
                    x: Spec.menuItemPadding
                    y: Livery.spaceChip
                    text: slot.modelData.group ?? ""
                    visible: slot.group
                }
                Entry {
                    id: entry
                    width: parent.width
                    visible: !slot.group
                    enabled: !(slot.modelData.disabled ?? false)
                    compact: root.compact
                    quiet: true
                    text: slot.modelData.text ?? ""
                    icon: slot.modelData.icon ?? ""
                    detail: slot.modelData.count ?? ""
                    loading: slot.modelData.loading ?? false
                    error: slot.modelData.error ?? false
                    selected: slot.index === root.current
                    focusItem: root
                    focused: root.ringed && slot.index === root.index
                    onClicked: root.chosen(slot.index)
                }
            }
        }
    }
}
