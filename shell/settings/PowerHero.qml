import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The battery, or on a desktop the profile in force; under it what happens when
// you step away.
Hero {
    id: root

    readonly property var view: Draft.view
    readonly property bool locks: view.lockByItself && view.lockAfter > 0
    // the time you are changing, in the place of the battery or the profile
    readonly property string changing: ["standby", "standbyAfter"].includes(Draft.touched) ? "standby" : Draft.touched === "lockAfter" ? "lock" : ""

    label: changing !== "" ? `${changing} after` : Power.available ? "battery" : Power.hasProfiles ? "profile in force" : "power"
    title: changing === "standby" ? (view.standby ? `${view.standbyAfter} min` : "off") : changing === "lock" ? Pages.say("lockAfter", view.lockAfter)
        : Power.available ? `${Power.percent}%` : Power.hasProfiles ? Power.profile : "no profiles"
    titleColor: changing !== "" || Power.available || Power.hasProfiles ? Livery.textPrimary : Livery.textTertiary
    ring: changing === "" && !Power.available && Power.hasProfiles ? Profile.flag(Power.profile, Livery) : null
    size: changing !== "" || Power.available ? Spec.heroValue : Spec.heroProfile
    rise: Spec.heroValueRise
    caption: view.standby ? `standby after ${view.standbyAfter} min` : "standby is off"
    aside: `up ${Computer.uptime}`
    buttons: [
        Label {
            anchors.verticalCenter: parent?.verticalCenter
            type: Livery.typeLabelPointer
            font.letterSpacing: 0
            color: Livery.textBody
            opacity: root.rest
            text: root.locks ? `lock after ${root.view.lockAfter} min` : "lock by itself is off"
        }
    ]

    Component.onCompleted: Computer.users++
    Component.onDestruction: Computer.users--
}
