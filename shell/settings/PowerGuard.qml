import QtQuick
import Quickshell
import qs.config
import qs.services

// Power saver once the battery is low, and back to what was there when it is not.
// Once each time: whoever picks another profile meanwhile keeps it.
Scope {
    id: root

    readonly property int below: Config.now.saverBelow
    readonly property bool low: below > 0 && Power.hasProfiles && Power.unplugged && Power.percent <= below

    PersistentProperties {
        id: kept
        property string before // the profile this took the place of
        property bool done: false
        reloadableId: "powerGuard"
    }
    onLowChanged: look()
    Component.onCompleted: look()

    function look(): void {
        if (low && !kept.done) {
            kept.done = true;
            if (Power.profile !== "power saver") {
                kept.before = Power.profile;
                Power.setProfile("power saver");
            }
        } else if (!low && kept.done && Power.hasProfiles) {
            if (kept.before !== "" && Power.profile === "power saver")
                Power.setProfile(kept.before);
            kept.before = "";
            kept.done = false;
        }
    }
}
