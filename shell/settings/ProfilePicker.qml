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
        spacing: Livery.spacePanel

        Repeater {
            model: Power.profiles

            Control {
                id: item

                required property int index
                required property string modelData
                readonly property bool chosen: index === root.current

                implicitWidth: ring.width + Livery.spaceIconLabel + name.implicitWidth
                implicitHeight: Livery.sizeHeightDefault
                radius: height / 2
                focusItem: root
                focused: root.ringed && index === root.index
                Accessible.role: Accessible.RadioButton
                Accessible.name: modelData
                Accessible.checked: chosen
                onClicked: Power.setProfile(modelData)

                Item {
                    id: ring
                    width: full.implicitWidth
                    height: parent.height

                    Ring {
                        id: full
                        anchors.centerIn: parent
                        flag: Profile.flag(item.modelData, item.look)
                        visible: item.chosen
                    }
                    Ring {
                        anchors.centerIn: parent
                        empty: true
                        visible: !item.chosen
                    }
                }
                Label {
                    id: name
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    color: item.chosen ? item.look.textPrimary : item.look.textSecondary
                    text: item.modelData
                }
            }
        }
    }
}
