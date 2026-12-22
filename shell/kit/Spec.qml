pragma Singleton

import Quickshell

// Measures livery draws on its boards but does not publish as tokens, in px and
// ms. Every line cites its board. When one becomes a token, delete it here.
Singleton {
    // 08 Vocabulary, Point
    readonly property int point: 6

    // the 1 px line around a surface, all boards
    readonly property int line: 1

    // 08, Sectors
    readonly property int sectorsWidth: 120
    readonly property int sectorHeight: 4
    readonly property int sectorGap: 3
    readonly property int sectorRadius: 2

    // 08, Ruler
    readonly property int tickWidth: 2
    readonly property int tickGap: 3
    readonly property int tickMinor: 8
    readonly property int tickMajor: 12
    readonly property int tickRadius: 1

    // 08, Ring
    readonly property int ring: 22
    readonly property int ringLine: 2
    readonly property int ringFlagLine: 3 // banded: the flag outside, chalk inside
    readonly property int ringEmpty: 10
    readonly property int ringEmptyLine: 1

    // 08, Rim
    readonly property real rimOpacity: 0.45
    readonly property int rimGlow: 18
    readonly property real rimGlowOpacity: 0.18
    readonly property int rimFade: 120 // 05 Motion, 02 a flag arrives

    // 08, Chequer
    readonly property int chequer: 48
    readonly property int chequerSquare: 5
    readonly property int chequerRadius: 6
    readonly property int chequerHold: 2000 // 05 Motion, 08 finished

    // 08, Bracket
    readonly property int bracketWidth: 12
    readonly property real bracketLine: 1.5
    readonly property int bracketRadius: 6
    readonly property int bracketInset: 2

    // 08, Kerb; the longest one is from 11 References, slider limits
    readonly property int kerbHeight: 4
    readonly property int kerbStripe: 3
    readonly property int kerbMax: 14
    readonly property int kerbStep: 3 // one key press past the end
    // livery's easing has no bounce
    readonly property real kerbSpring: 4
    readonly property real kerbDamping: 0.18
    readonly property real kerbSettle: 0.05

    // 08, Pill
    readonly property int pillPadding: 9
    readonly property int pillPaddingCount: 7
    readonly property int pillWeight: 500
    readonly property real pillTracking: 0.02

    // 08, Panel; the travel is from 05 Motion, 06 panels
    readonly property int panelTravel: 24

    // 08, Well
    readonly property int wellPadding: 10

    // 08, Heartbeat; the beat is from 05 Motion, 04 heartbeat
    readonly property int heart: 8
    readonly property int heartHalo: 4
    readonly property real heartHaloOpacity: 0.18
    readonly property int beatRise: 120
    readonly property int beatFall: 140
    readonly property int beatRest: 500
    readonly property real beatLub: 1.35
    readonly property real beatDub: 1.2
    readonly property real beatDim: 0.85
}
