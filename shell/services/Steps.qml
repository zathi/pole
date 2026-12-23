pragma Singleton

import QtQuick
import Quickshell

// The fixed amounts and waits the services follow, each with where it comes from.
Singleton {
    // "volume and brightness step"
    readonly property int coarse: 5
    readonly property int fine: 1

    // "transfers": no progress for this long is stalled
    readonly property int stall: 5000

    // ours: no board shows them
    readonly property int retry: 1000 // before asking a lost service again
    readonly property int settle: 100 // bus names change in bursts
    readonly property int clock: 1000 // how often a playing track's position moves

    // one step from a percentage, snapped to the grid, inside 0 to 100
    function from(value: int, up: bool, small: bool): int {
        return by(value, up, small ? fine : coarse);
    }
    function by(value: int, up: bool, step: int): int {
        const next = up ? Math.floor(value / step) * step + step : Math.ceil(value / step) * step - step;
        return Math.max(0, Math.min(100, next));
    }
}
