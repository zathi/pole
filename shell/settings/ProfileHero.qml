import QtQuick
import qs
import qs.kit
import qs.config
import qs.settings

// What the profile changes, and whether it is in force.
Hero {
    id: root

    readonly property string name: Pages.open
    readonly property var set: Config.profileSet(name)
    readonly property var changes: Object.keys(set)
    readonly property bool on: Profiles.active === name
    readonly property string reason: Profiles.reason(name)

    label: changes.map(n => `${Pages.settings[n].title}: ${Pages.say(n, set[n])}`).join(" · ") || "it changes nothing yet"
    title: name
    size: Spec.heroValue
    rise: Spec.heroValueRise
    aside: "the rest stays as on the other pages"
    caption: on ? "in force · " + (Profiles.hand === name ? "you picked it" : reason)
        : Profiles.active !== "" ? `${Profiles.active} is in force`
        : reason !== "" ? "waits for its next time · " + reason : "not in force"
    buttons: [
        Button {
            text: root.on ? "stop using" : "use now"
            onClicked: root.on ? Profiles.stop() : Profiles.use(root.name)
        }
    ]
}
