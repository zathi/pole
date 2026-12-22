pragma Singleton

import Quickshell

// The lock's and the standby's geometry and timings, each with where it comes
// from. Written for a 1080 px tall screen and scaled by k.
// "Board 06", "27" and "46" are the old Pole's Lock, Standby and Gestures;
// "lock board" is "lock" on the first look of Pole on livery.
Singleton {
    readonly property int height: 1080 // "proportional size"

    // the island at rest
    readonly property int islandTop: 12
    readonly property int islandWidth: 200
    readonly property int islandHeight: 36
    readonly property int islandRadius: 18

    // the five lamps: lock board
    readonly property int lamps: 5
    readonly property int lamp: 7
    readonly property int lampGap: 10
    readonly property int lampPace: 200

    // clock, day, field; the places are board 06
    readonly property int clock: 220
    readonly property real clockTop: 190 / 900 // of the screen
    readonly property real fieldTop: 560 / 900
    readonly property int clockGap: 24
    readonly property int ruler: 232
    readonly property int fieldWidth: 340
    readonly property int fieldHeight: 48
    readonly property int fieldPadding: 20
    readonly property int submit: 36
    readonly property int submitInset: 6
    readonly property int formGap: 14

    // the dots of the password: board 46, R1
    readonly property int dot: 7
    readonly property int dotGap: 8
    readonly property int slide: 9
    readonly property real flash: 0.6
    readonly property int lockUp: 160 // flash and slide
    readonly property int recover: 320 // the flash is gone
    readonly property int clear: 640 // the dots fade
    readonly property int smudgeHeight: 16
    readonly property int smudgeBlur: 16
    readonly property real smudgeOpacity: 0.35
    readonly property real errorLine: 1.5 // lock board

    // "after five tries, PAM's reason as is"
    readonly property int tries: 5

    // the bottom pills: board 06
    readonly property int pillHeight: 44
    readonly property int pillMargin: 24
    readonly property int pillPadding: 16
    readonly property int pillGap: 12
    readonly property int cover: 28
    readonly property int trackWidth: 260
    readonly property int batteryWidth: 36
    readonly property int batteryHeight: 6
    readonly property int menuWidth: 200 // old board 18, L6

    // standby: board 27
    readonly property int dimClock: 180
    readonly property int trackBottom: 40
    readonly property int drift: 4 // each minute
    readonly property int driftMax: 12 // away from the centre, at most
}
