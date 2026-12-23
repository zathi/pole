import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.settings

// The parts of a page, side by side. The arrows go from one to the next.
Roving {
    id: root

    property var pages: []
    property int current: 0

    signal chosen(string page)

    implicitWidth: row.width
    implicitHeight: Livery.sizeHeightField
    count: pages.length
    onCurrentChanged: index = Math.max(0, current)
    Component.onCompleted: index = Math.max(0, current)
    onMoved: i => chosen(pages[i])
    onPicked: i => chosen(pages[i])

    Row {
        id: row
        spacing: Livery.spaceChip

        Repeater {
            model: root.pages

            Control {
                id: tab

                required property int index
                required property string modelData
                readonly property var page: Pages.find(modelData)
                readonly property bool here: index === root.current
                readonly property color ink: here || hovered || ringed ? look.textPrimary : look.textSecondary

                implicitWidth: words.x + words.width + Spec.tabPadding
                implicitHeight: Livery.sizeHeightField
                radius: Livery.radiusControlL
                focusItem: root
                focused: root.ringed && index === root.index
                Accessible.role: Accessible.PageTab
                Accessible.name: page?.tab ?? ""
                Accessible.selected: here
                onClicked: root.chosen(modelData)

                Rectangle {
                    anchors.fill: parent
                    radius: tab.radius
                    color: tab.here && !tab.held ? tab.look.bgHover : tab.surface("transparent")
                }
                Icon {
                    size: Spec.menuIcon
                    line: Kit.Spec.glyphLineSmall
                    id: icon
                    x: Spec.menuRow
                    anchors.verticalCenter: parent.verticalCenter
                    name: tab.page?.icon ?? ""
                    color: tab.here ? tab.look.signalSelect : tab.ink
                }
                Label {
                    id: words
                    x: icon.x + icon.width + Livery.spaceIconLabel
                    anchors.verticalCenter: parent.verticalCenter
                    font.weight: Livery.typeTitlePointer.weight
                    color: tab.ink
                    text: tab.page?.tab ?? ""
                }
            }
        }
    }
}
