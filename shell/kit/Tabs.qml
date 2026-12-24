import QtQuick
import qs

// Changes what you see. Arrows move between tabs, Enter shows one.
Roving {
    id: root

    property var model: []
    property int current: 0
    property color ink: root.look.textSecondary // of the ones not chosen, for a ground that is not the theme's
    property int demoIndex: -1 // gallery only
    property string demo: ""

    signal chosen(int index)

    function choose(i: int): void {
        index = i;
        chosen(i);
    }

    count: model.length
    onCurrentChanged: index = Math.max(0, current)
    implicitWidth: row.implicitWidth
    implicitHeight: Livery.sizeHeightDense
    onPicked: i => choose(i)

    Row {
        id: row
        spacing: Livery.spaceChip

        Repeater {
            model: root.model

            Control {
                id: item

                required property int index
                required property string modelData
                readonly property bool chosen: index === root.current

                implicitWidth: name.implicitWidth + 2 * Spec.fieldPadding
                implicitHeight: Livery.sizeHeightDense
                radius: Spec.tabRadius
                focusItem: root
                focused: root.ringed && index === root.index
                demo: index === root.demoIndex ? root.demo : ""
                Accessible.role: Accessible.PageTab
                Accessible.name: modelData
                Accessible.selected: chosen
                onClicked: root.choose(index)

                Rectangle {
                    anchors.fill: parent
                    radius: item.radius
                    color: item.chosen && item.enabled ? root.look.bgInverse : item.surface("transparent")
                }
                Label {
                    id: name
                    anchors.centerIn: parent
                    color: !item.enabled ? root.look.textDisabled
                        : item.chosen ? root.look.textInverse
                        : item.hovered || item.held || item.ringed ? root.look.textPrimary : root.ink
                    text: item.modelData
                }
            }
        }
    }
}
