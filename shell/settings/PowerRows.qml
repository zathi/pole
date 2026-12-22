import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The power profile is the computer's, not a setting of Pole's.
Group {
    property string query
    readonly property bool any: query === "" || Pages.has(["power profile", ...Power.profiles].join(" "), query)

    SettingRow {
        title: "power profile"
        text: Power.hasProfiles ? "how hard the computer works" : Power.profilesWhy
        enabled: Power.hasProfiles

        ProfilePicker {}
    }
}
