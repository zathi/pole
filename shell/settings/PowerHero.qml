import QtQuick
import qs
import qs.kit
import qs.config
import qs.services
import qs.settings

// The battery, or on a desktop the profile in force; under it what happens when
// you step away.
Hero {
    id: root

    readonly property bool locks: Config.now.lockByItself && Config.now.lockAfter > 0

    label: Power.available ? "battery" : Power.hasProfiles ? "profile in force" : "power"
    title: Power.available ? `${Power.percent}%` : Power.hasProfiles ? Power.profile : "no profiles"
    titleColor: Power.available || Power.hasProfiles ? Dark.textPrimary : Dark.textTertiary
    ring: !Power.available && Power.hasProfiles ? Profile.flag(Power.profile, Dark) : null
    size: Power.available ? Spec.heroValue : Spec.heroProfile
    rise: Spec.heroValueRise
    caption: Config.now.standby ? `standby after ${Config.now.standbyAfter} min` : "standby is off"
    aside: `up ${Computer.uptime}`
    buttons: [
        Label {
            anchors.verticalCenter: parent?.verticalCenter
            type: Livery.typeLabelPointer
            font.letterSpacing: 0
            color: Dark.textBody
            opacity: root.rest
            text: root.locks ? `lock after ${Config.now.lockAfter} min` : "lock by itself is off"
        }
    ]

    Component.onCompleted: Computer.users++
    Component.onDestruction: Computer.users--
}
