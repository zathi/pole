pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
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

    // Stopping the charge early, which makes a battery last. The computer keeps it, not
    // Pole; UPower only offers it where the battery can.
    property string limitPath // of that battery, or ""
    property bool limited: false
    property int limitAt: 0 // percent, or 0 when it does not say
    function limit(on: bool): void {
        if (limitPath !== "")
            setLimit.exec(["busctl", "--system", "call", "org.freedesktop.UPower", limitPath,
                "org.freedesktop.UPower.Device", "EnableChargeThreshold", "b", String(on)]);
    }
    function readLimit(): void {
        if (available)
            limits.running = true;
    }
    onAvailableChanged: readLimit()
    Process {
        id: setLimit
        onExited: root.readLimit()
    }
    Process {
        id: limits
        command: ["sh", "-c", `
            name=org.freedesktop.UPower
            for path in $(busctl --system call $name /org/freedesktop/UPower $name EnumerateDevices | tr -d '"'); do
                case $path in /*) ;; *) continue ;; esac
                has=$(busctl --system get-property $name $path $name.Device ChargeThresholdSupported 2> /dev/null)
                [ "$has" = "b true" ] || continue
                echo $path $(busctl --system get-property $name $path $name.Device ChargeThresholdEnabled ChargeEndThreshold)
                break
            done`]
        stdout: StdioCollector {
            onStreamFinished: {
                // path b true u 80
                const [path, , on, , at] = text.trim().split(" ");
                root.limitPath = path ?? "";
                root.limited = on === "true";
                root.limitAt = at > 0 && at < 100 ? Number(at) : 0;
            }
        }
    }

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
