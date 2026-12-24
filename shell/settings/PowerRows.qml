import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The power profile, which is the computer's and not a setting of Pole's, and what
// happens when you step away.
Cards {
    id: root

    Component.onCompleted: Power.readLimit()

    Card {
        at: "left"
        label: "Now"

        SettingRow {
            title: "Power profile"
            text: Power.hasProfiles ? "" : Power.profilesWhy
            hint: "How hard the computer works"
            enabled: Power.hasProfiles

            ProfilePicker {}
        }
        SettingRow {
            title: "Stop charging early"
            text: `${Power.limitAt > 0 ? `At ${Power.limitAt}%, so` : "So"} that the battery lasts longer; the computer keeps it`
            visible: Power.limitPath !== ""

            Toggle {
                on: Power.limited
                Accessible.name: "Stop charging early"
                onToggled: on => Power.limit(on)
            }
        }
    }
    Card {
        at: "right"
        label: "When you step away"

        IdleLine { width: parent.width }
        Setting { name: "standby" }
        Setting { name: "dimAfter" }
        Setting { name: "suspendAfter" }
    }
    Card {
        at: "left"
        label: "Power saver"

        Setting { name: "followPowerSaver" }
        Setting {
            name: "saverBelow"
            visible: Pages.shows(name)
        }
    }
}
