import QtQuick
import Quickshell
import qs
import qs.kit
import qs.island

// The time, on the centre line.
Mono {
    font.pixelSize: Math.max(Spec.clock, Spec.typeMin / k)
    font.weight: Spec.clockWeight
    color: Dark.textPrimary
    text: Dates.two(clock.hours) + ":" + Dates.two(clock.minutes)

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
