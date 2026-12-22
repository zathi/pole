import QtQuick
import qs

// Only one can be true, applied with Save. The arrows move and pick.
Roving {
    id: root

    property var model: []
    property int current: 0
    property bool across: false // side by side
    property string demo: "" // gallery only

    signal chosen(int index)

    function choose(i: int): void {
        index = i;
        chosen(i);
    }

    count: model.length
    onCurrentChanged: index = Math.max(0, current)
    vertical: true
    implicitWidth: grid.implicitWidth
    implicitHeight: grid.implicitHeight
    onMoved: i => choose(i)
    onPicked: i => choose(i)

    Grid {
        id: grid
        columns: root.across ? root.count : 1
        spacing: Livery.spaceControls

        Repeater {
            model: root.model

            Control {
                id: item

                required property int index
                required property string modelData
                readonly property bool chosen: index === root.current

                implicitWidth: Spec.box + (modelData === "" ? 0 : Spec.boxGap + name.implicitWidth)
                implicitHeight: Math.max(Spec.box, modelData === "" ? 0 : name.implicitHeight)
                radius: Spec.box / 2
                focusItem: root
                focused: root.ringed && index === root.index
                demo: root.demo
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData
                Accessible.checked: chosen
                onClicked: root.choose(index)

                Rectangle {
                    width: Spec.box
                    height: Spec.box
                    anchors.verticalCenter: parent.verticalCenter
                    radius: height / 2
                    color: item.enabled ? item.surface(root.look.bgControl) : root.look.bgGroup
                    border.width: item.chosen ? Spec.radioLine : Spec.line
                    border.color: !item.enabled ? root.look.bgHover : item.chosen ? root.look.textPrimary : root.look.lineDefault

                    Point {
                        anchors.centerIn: parent
                        flag: item.enabled ? root.look.textPrimary : root.look.textDisabled
                        visible: item.chosen
                    }
                }
                Label {
                    id: name
                    x: Spec.box + Spec.boxGap
                    anchors.verticalCenter: parent.verticalCenter
                    color: item.enabled ? root.look.textPrimary : root.look.textDisabled
                    text: item.modelData
                }
            }
        }
    }
}
