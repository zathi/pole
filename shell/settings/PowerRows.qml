import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The power profile, which is the computer's and not a setting of Pole's, and what
// happens when you step away.
Cards {
    id: root

    Card {
        at: "left"
        label: "Now"

        SettingRow {
            title: "Power profile"
            text: Power.hasProfiles ? "How hard the computer works" : Power.profilesWhy
            enabled: Power.hasProfiles

            ProfilePicker {}
        }
    }
    Card {
        at: "right"
        label: "When you step away"

        IdleLine { width: parent.width }
        Setting { name: "standby" }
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
