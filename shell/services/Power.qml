pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

// The laptop battery, the batteries of other devices, and the power profile.
Singleton {
    id: root

    readonly property bool upower: Bus.systemOwner("org.freedesktop.UPower") !== 0
    readonly property bool available: battery !== null
    readonly property string why: available ? "" : upower ? "This computer has no battery" : "UPower is not running"

    readonly property UPowerDevice battery:
        upower && (UPower.displayDevice?.isLaptopBattery ?? false) ? UPower.displayDevice : null
    readonly property int percent: Math.round((battery?.percentage ?? 0) * 100)
    readonly property bool unplugged: available && UPower.onBattery
    readonly property bool charging: battery?.state === UPowerDeviceState.Charging
    readonly property int minutes: // to empty, or to full while charging; 0 when unknown
        Math.round((charging ? battery?.timeToFull ?? 0 : battery?.timeToEmpty ?? 0) / 60)

    // a mouse, a controller, headphones
    readonly property list<UPowerDevice> devices: upower ? UPower.devices.values.filter(d =>
        d.ready && !d.powerSupply && d.type !== UPowerDeviceType.LinePower) : []

    readonly property bool hasProfiles: Bus.systemOwner("org.freedesktop.UPower.PowerProfiles") !== 0
    // how a profile is written; its name is what the launcher and the settings keep
    function title(name: string): string {
        return ({ "performance": "Performance", "balanced": "Balanced", "power saver": "Power saver" })[name] ?? name;
    }
    readonly property string profilesWhy: hasProfiles ? "" : "power-profiles-daemon is not running"
    readonly property var profiles: !hasProfiles ? []
        : (PowerProfiles.hasPerformanceProfile ? ["performance"] : []).concat(["balanced", "power saver"])
    readonly property string profile: !hasProfiles ? "" : {
        [PowerProfile.Performance]: "performance",
        [PowerProfile.Balanced]: "balanced",
        [PowerProfile.PowerSaver]: "power saver"
    }[PowerProfiles.profile]

    function setProfile(name: string): void {
        if (profiles.includes(name))
            PowerProfiles.profile = name === "performance" ? PowerProfile.Performance
                : name === "balanced" ? PowerProfile.Balanced : PowerProfile.PowerSaver;
    }
}
