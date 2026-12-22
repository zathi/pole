import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The power profile, which is the computer's and not a setting of Pole's, and what
// happens when you step away.
Column {
    id: root

    spacing: Spec.gap

    Group {
        width: parent.width

        SettingRow {
            title: "power profile"
            text: Power.hasProfiles ? "how hard the computer works" : Power.profilesWhy
            enabled: Power.hasProfiles

            ProfilePicker {}
        }
    }
    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "when you step away" }
        Group {
            width: parent.width

            IdleLine { width: parent.width }
            Setting { name: "standby" }
        }
    }
    Column {
        width: parent.width
        spacing: Spec.labelGap

        SmallLabel { text: "power saver" }
        Group {
            width: parent.width

            Setting { name: "followPowerSaver" }
        }
    }
}
