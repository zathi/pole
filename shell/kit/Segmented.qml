import QtQuick
import qs

// Pick one of two to four short values, all visible. It sets a value; Tabs
// change what you see.
Roving {
    id: root

    property var model: []
    property int current: 0
    property bool onTile: true // on the light its track is dark, with a line. False on black
    property int demoIndex: -1 // gallery only
    property string demo: ""

    signal chosen(int index)

    function choose(i: int): void {
        index = i;
        chosen(i);
    }

    count: model.length
    onCurrentChanged: index = Math.max(0, current)
    implicitWidth: row.implicitWidth + 2 * Spec.segmentPadding
    implicitHeight: Livery.sizeHeightDense + 2 * Spec.segmentPadding
    onMoved: i => choose(i)

    Rectangle {
        anchors.fill: parent
        radius: Livery.radiusControl
        readonly property bool sunk: root.onTile && Look.lit(root.look) // bgControl is the colour of the tile
        color: sunk ? root.look.bgGround : root.look.bgControl
        border.width: sunk ? Spec.line : 0
        border.color: root.look.lineHairline
    }

    Row {
        id: row
        x: Spec.segmentPadding
        y: Spec.segmentPadding
        spacing: Spec.segmentGap

        Repeater {
            model: root.model

            Control {
                id: item

                required property int index
                required property string modelData
                readonly property bool chosen: index === root.current

                implicitWidth: name.implicitWidth + 2 * Spec.fieldPadding
                implicitHeight: Livery.sizeHeightDense
                radius: Livery.radiusControlS
                focusItem: root
                focused: root.ringed && index === root.index
                demo: index === root.demoIndex ? root.demo : ""
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData
                Accessible.checked: chosen
                onClicked: root.choose(index)

                Rectangle {
                    anchors.fill: parent
                    radius: item.radius
                    color: item.chosen ? (item.enabled ? root.look.bgInverse : root.look.bgHover) : item.surface("transparent")
                }
                Label {
                    id: name
                    anchors.centerIn: parent
                    type: Livery.typeBodyPointer
                    font.weight: Spec.partWeight
                    color: !item.enabled ? root.look.textDisabled
                        : item.chosen ? root.look.textInverse
                        : item.hovered || item.held || item.ringed ? root.look.textPrimary : root.look.textTertiary
                    text: item.modelData
                }
            }
        }
    }
}
