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
    readonly property string changing: ["standby", "standbyAfter"].includes(Draft.touched) ? "standby" : Draft.touched === "lockAfter" ? "lock"
        : ({ dimAfter: "dim", suspendAfter: "suspend" })[Draft.touched] ?? ""

    label: changing !== "" ? `${Pages.capital(changing)} after` : Power.available ? "Battery" : Power.hasProfiles ? "Profile in force" : "Power"
    title: changing === "standby" ? (view.standby ? `${view.standbyAfter} min` : "Off") : changing === "lock" ? Pages.shown("lockAfter", view.lockAfter)
        : changing !== "" ? Pages.shown(Draft.touched, view[Draft.touched])
        : Power.available ? `${Power.percent}%` : Power.hasProfiles ? Pages.capital(Power.profile) : "No profiles"
    titleColor: changing !== "" || Power.available || Power.hasProfiles ? Livery.textPrimary : Livery.textTertiary
    ring: changing === "" && !Power.available && Power.hasProfiles ? Profile.flag(Power.profile, Livery) : null
    caption: [view.standby ? `Standby after ${view.standbyAfter} min` : "Standby is off", locks ? `lock after ${view.lockAfter} min` : "lock by itself is off"].join(" · ")
    aside: `Up ${Computer.uptime}`

    Component.onCompleted: Computer.users++
    Component.onDestruction: Computer.users--
}
