import QtQuick
import qs
import qs.kit
import qs.services
import qs.settings

// The hours of the night light, and why it cannot be there.
Cards {
    Card {
        at: "right"
        visible: Draft.base.nightLight

        Hours {
            title: "The hours of the night"
            text: "It starts and ends at once"
            from: "nightFrom"
            to: "nightTo"
            lit: Livery.signalNight
            starts: "Warm"
            ends: "As before"
        }
        SettingRow {
            title: "It is not working"
            text: NightLight.why
            error: true
            visible: NightLight.why !== ""
        }
    }
}
