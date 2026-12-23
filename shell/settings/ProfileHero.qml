import QtQuick
import qs
import qs.kit
import qs.settings

// What the profile changes, and whether it is in force.
Hero {
    id: root

    readonly property string name: Pages.open
    readonly property var set: Draft.profileSet(name)
    readonly property var changes: Object.keys(set)
    readonly property bool on: Profiles.active === name
    readonly property string reason: Profiles.reason(name)

    label: changes.map(n => `${Pages.settings[n].title}: ${Pages.shown(n, set[n])}`).join(" · ") || "It changes nothing yet"
    title: Pages.capital(name)
    size: Spec.heroValue
    rise: Spec.heroValueRise
    aside: "The rest stays as on the other pages"
    caption: on ? "In force · " + (Profiles.hand === name ? "you picked it" : reason)
        : Profiles.active !== "" ? `${Pages.capital(Profiles.active)} is in force`
        : reason !== "" ? "Waits for its next time · " + reason : "Not in force"
    buttons: [
        Button {
            text: root.on ? "Stop using" : "Use now"
            onClicked: root.on ? Profiles.stop() : Profiles.use(root.name)
        }
    ]
}
