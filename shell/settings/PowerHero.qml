import QtQuick
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The battery, or on a desktop the profile in force; beside it what happens
// after how many minutes without touching anything.
Hero {
    id: root

    readonly property var marks: [
        ...(Config.now.standby ? [["standby", Config.now.standbyAfter]] : []),
        ...(Config.now.lockByItself && Config.now.lockAfter > 0 ? [["lock", Config.now.lockAfter]] : [])
    ]

    shaded: false
    caption: marks.length === 0 ? "nothing happens by itself"
        : marks.map(([name, after]) => `${name} after ${after} min`).join(" · ")

    Row {
        x: Spec.padding
        y: Spec.padding
        spacing: Livery.spaceControls

        Ring {
            anchors.verticalCenter: parent.verticalCenter
            banded: true
            flag: Profile.flag(Power.profile, Dark)
            visible: !Power.available && Power.hasProfiles
        }
        Label {
            type: Power.available ? Livery.typeDisplayLPointer : Livery.typeDisplaySPointer
            color: Power.available || Power.hasProfiles ? Dark.textPrimary : Dark.textTertiary
            text: Power.available ? `${Power.percent}%` : Power.hasProfiles ? Power.profile : "no power profiles"
        }
    }

    Item {
        id: line
        anchors.right: parent.right
        anchors.rightMargin: Spec.padding
        anchors.verticalCenter: parent.verticalCenter
        width: Spec.awayWidth
        height: Spec.awayTick

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: Spec.line
            color: Dark.lineDefault
        }
        Label {
            anchors.top: parent.bottom
            anchors.topMargin: Livery.spaceIconLabel
            type: Livery.typeLabelPointer
            color: Dark.textTertiary
            text: "0"
        }
        Label {
            anchors.top: parent.bottom
            anchors.topMargin: Livery.spaceIconLabel
            anchors.right: parent.right
            type: Livery.typeLabelPointer
            color: Dark.textTertiary
            text: `${Spec.awayMinutes} min`
        }
        Repeater {
            model: root.marks

            Item {
                id: mark

                required property var modelData
                required property int index

                x: line.width * modelData[1] / Spec.awayMinutes
                height: line.height

                Rectangle {
                    anchors.horizontalCenter: parent.left
                    width: Spec.line
                    height: parent.height
                    color: Dark.textPrimary
                }
                // the second one below, so that two close marks never touch
                Label {
                    anchors.horizontalCenter: parent.left
                    y: mark.index === 0 ? -height - Livery.spaceIconLabel : line.height + Livery.spaceIconLabel
                    type: Livery.typeCaptionPointer
                    color: Dark.textPrimary
                    text: mark.modelData[0]
                }
            }
        }
    }
}
