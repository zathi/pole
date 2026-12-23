import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.settings

// How the island sits, drawn. The arrows move and pick, and the real island follows.
Roving {
    id: root

    readonly property var model: [
        { value: "auto", text: "Picks for you", floats: true, hangs: true },
        { value: "island", text: "Below the edge", floats: true, hangs: false },
        { value: "notch", text: "From the edge", floats: false, hangs: true }
    ]
    readonly property int current: model.findIndex(m => m.value === Config.now.islandShape)

    function choose(i: int): void {
        index = i;
        Config.set("islandShape", model[i].value);
    }

    count: model.length
    onCurrentChanged: index = Math.max(0, current)
    Component.onCompleted: index = Math.max(0, current)
    implicitHeight: row.height
    ticks: true
    onMoved: i => choose(i)
    onTicked: i => choose(i)

    Row {
        id: row
        spacing: Kit.Spec.fieldGap

        Repeater {
            model: root.model

            Control {
                id: item

                required property int index
                required property var modelData

                width: (root.width - (root.count - 1) * row.spacing) / root.count
                height: words.y + words.height + Livery.spaceControls
                radius: Livery.radiusControlL
                focusItem: root
                focused: root.ringed && index === root.index
                Accessible.role: Accessible.RadioButton
                Accessible.name: `${Pages.capital(modelData.value)}, ${modelData.text}`
                Accessible.checked: index === root.current
                onClicked: root.choose(index)

                Rectangle {
                    anchors.fill: parent
                    radius: item.radius
                    color: item.surface(Livery.bgGroup)
                    border.width: item.index === root.current ? Spec.pickLine : Spec.line
                    border.color: item.index === root.current ? Livery.signalSelect : Livery.lineDefault
                }
                Rectangle {
                    id: screen
                    x: Livery.spaceControls
                    y: Livery.spaceControls
                    width: parent.width - 2 * x
                    height: Spec.shapeScreen
                    radius: Livery.radiusControlS
                    color: Livery.bgHover

                    // hanging: solid, or only a line where auto may also put it
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Spec.shapeNotch
                        height: Spec.shapeTall
                        bottomLeftRadius: height / 2
                        bottomRightRadius: height / 2
                        color: item.modelData.floats ? "transparent" : Livery.bgFloat
                        border.width: item.modelData.floats ? Spec.line : 0
                        border.color: Livery.textDisabled
                        visible: item.modelData.hangs
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: Spec.shapeTop
                        width: Spec.shapeIsland
                        height: Spec.shapeTall
                        radius: height / 2
                        color: Livery.bgFloat
                        visible: item.modelData.floats
                    }
                }
                Column {
                    id: words
                    x: Livery.spaceControls
                    anchors.top: screen.bottom
                    anchors.topMargin: Kit.Spec.fieldGap

                    Label { text: Pages.capital(item.modelData.value) }
                    Label {
                        type: Livery.typeCaptionPointer
                        color: Livery.textTertiary
                        text: item.modelData.text
                    }
                }
            }
        }
    }
}
