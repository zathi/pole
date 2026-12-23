import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The power profiles as rings, each with its name. The arrows move and pick.
Roving {
    id: root

    readonly property int current: Power.profiles.indexOf(Power.profile)

    count: Power.profiles.length
    onCurrentChanged: index = Math.max(0, current)
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight
    onMoved: i => Power.setProfile(Power.profiles[i])
    onPicked: i => Power.setProfile(Power.profiles[i])

    Row {
        id: row
        spacing: Livery.spaceChip

        Repeater {
            model: Power.profiles

            Control {
                id: item

                required property int index
                required property string modelData
                readonly property bool chosen: index === root.current

                implicitWidth: ring.x + ring.width + Livery.spaceIconLabel + name.implicitWidth + Livery.spaceControls
                implicitHeight: Livery.sizeHeightDefault
                focusItem: root
                focused: root.ringed && index === root.index
                Accessible.role: Accessible.RadioButton
                Accessible.name: Pages.capital(modelData)
                Accessible.checked: chosen
                onClicked: Power.setProfile(modelData)

                Rectangle {
                    anchors.fill: parent
                    radius: item.radius
                    color: item.chosen && !item.held ? item.look.bgHover : item.surface("transparent")
                }
                Ring {
                    id: ring
                    x: Spec.profilePadding
                    implicitWidth: Spec.profileRing
                    anchors.verticalCenter: parent.verticalCenter
                    flag: Profile.flag(item.modelData, item.look)
                }
                Label {
                    id: name
                    anchors.right: parent.right
                    anchors.rightMargin: Livery.spaceControls
                    anchors.verticalCenter: parent.verticalCenter
                    color: item.chosen ? item.look.textPrimary : item.look.textSecondary
                    text: Pages.capital(item.modelData)
                }
            }
        }
    }
}
