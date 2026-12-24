import QtQuick
import Quickshell
import qs
import qs.kit
import qs.pills as Pills
import qs.settings
import qs.wallpaper as Walls

// This screen, drawn, with your changes on it before they are saved. The banner sees
// its top, where the island is, or goes down to the pills at its bottom.
Hero {
    id: root

    readonly property string kind: Pages.scene // look, wall, warm, island, note or pills
    readonly property bool off: !Pages.isOn(low ? Pages.bottom : "island", view) && ["island", "pills"].includes(kind)
    readonly property var view: Draft.view
    readonly property bool low: kind === "pills"
    readonly property var pictures: Shared.wallpapers
    readonly property string picture: Draft.wallpaperOn(kind === "wall" ? Pages.wall : "")
    readonly property int at: pictures.indexOf(picture)

    // the hours are what you are changing: the day, in its theme
    readonly property bool light: view.themeByDay && ["themeByDay", "dayFrom", "dayTo"].includes(Draft.touched)

    // a window reaches the edges, and what hides from it is away until peek
    property bool windowed: false
    property bool peek: true
    readonly property bool hangs: view.islandShape === "notch" || view.islandShape === "auto" && windowed
    readonly property bool clings: hangs && !view.shelfFloats // the pills at the bottom
    readonly property bool there: view.shelf && view.bottomPills !== "off" && (view.bottomPills === "reserve" || !windowed || peek)

    property bool open: false // the island, with a notification
    property bool pointed: false // the pointer rests on it
    property bool peeks: false // the windows of an app, over the dock
    property int stays: 0 // ms
    readonly property string output: QsWindow.window?.screen?.name ?? ""
    readonly property bool gone: !view.island || view.islandOff.includes(output) // no island on this screen
    property var said: ({ from: "", text: "" })
    // where a notification of the app changed last goes: 0 the island, 1 the list, 2 nowhere
    readonly property int goes: !["quietApps", "mutedApps"].includes(Draft.touched) ? 0
        : view.mutedApps.includes(Draft.last.about) ? 2 : view.quietApps.includes(Draft.last.about) ? 1 : 0

    function turn(by: int): void {
        Draft.pickWallpaper(Pages.wall, pictures[(at + by + pictures.length) % pictures.length]);
    }
    // what a change does, played once
    function play(name: string): void {
        later.stop();
        hide.stop();
        peek = true;
        windowed = kind === "pills" && (name !== "shelfLit" || view.shelfFloats); // hanging under it, they are plain
        if (name === "islandShape" && view.islandShape === "auto") {
            windowed = true;
            later.restart();
        } else if (["topStrip", "topReturns", "bottomPills"].includes(name)) {
            windowed = true;
            peek = view[kind === "pills" ? "bottomPills" : "topStrip"] !== "auto";
            if (!peek)
                later.restart();
        }
        if (name === "wallpaperChange")
            wall.play();
        points.running = name === "dockGrows" && view.dockGrows;
        glance.stop();
        glimpse.stop();
        reach.stop();
        hand.opacity = 0;
        pointed = false;
        // off, they show for a moment and leave
        peeks = name === "windowPreviews" && !view.windowPreviews;
        if (peeks)
            glimpse.restart();
        else if (["windowPreviews", "previewAfter"].includes(name) && view.windowPreviews)
            glance.restart();
        const about = Draft.last.about;
        if (name === "pillsLinger") {
            windowed = true;
            peek = true;
            hide.restart();
        }
        if (name === "levelFor" || ["momentsOff", "momentOrder"].includes(name) && about === "level")
            tell(name, "level", "Volume", "40%");
        else if (["momentsOff", "momentOrder"].includes(name) && about !== "")
            tell(name, about, ...{ notification: ["Messages", "Dinner at eight?"], charging: ["Charging", "80%"],
                finished: ["Ready", "Saved to pictures"], break: ["Break reminder", "Time to stretch"] }[about]);
        else if (name === "openAfter") {
            quiet();
            if (!gone)
                reach.restart();
        } else if (name === "islandPage")
            notify("Opens on", Pages.shown(name, view.islandPage));
        else if (name === "islandClean")
            notify("Messages", "Dinner at eight?");
        else if (name === "breakReminder" && view.breakReminder > 0)
            notify("Break reminder", `After ${view.breakReminder} h at the computer`);
        else if (kind === "note")
            notify("", "");
        else if (name !== "")
            quiet();
    }
    function quiet(): void {
        stay.stop();
        again.stop();
        open = false;
    }
    function notify(from: string, text: string): void {
        quiet();
        if (goes > 0 || !view.island)
            return;
        const app = ["quietApps", "mutedApps"].includes(Draft.touched) ? Pages.nameOf(Draft.last.about) : "Messages";
        said = from !== "" ? { from, text } : { from: app, text: "Dinner at eight?" };
        stays = view.closeAfter * 1000;
        again.restart();
    }
    function tell(name: string, kind: string, from: string, text: string): void {
        quiet();
        if (view.momentsOff.includes(kind))
            return;
        said = { from, text };
        stays = kind === "level" ? view.levelFor * 1000 : view.closeAfter * 1000;
        again.restart();
    }
    // the pointer left: it waits, then hides
    Timer {
        id: hide
        interval: root.view.pillsLinger * 1000
        onTriggered: { root.peek = false; later.restart(); }
    }
    Timer {
        id: points
        interval: Spec.deskShow
    }
    // the pointer rests on an app, then its windows show for a moment
    Timer {
        id: glance
        interval: root.view.previewAfter * 1000
        onTriggered: { root.peeks = true; glimpse.restart(); }
    }
    Timer {
        id: glimpse
        interval: Spec.deskShow
        onTriggered: root.peeks = false
    }
    // a pointer goes to the island, rests or clicks there, and it opens
    SequentialAnimation {
        id: reach
        ScriptAction { script: { hand.x = desk.width / 2 + Spec.handAway; hand.y = Spec.handFrom; } }
        NumberAnimation { target: hand; property: "opacity"; to: 1; duration: Motion.fade }
        ParallelAnimation {
            Morph { target: hand; property: "x"; to: (desk.width - hand.width) / 2 }
            Morph { target: hand; property: "y"; to: sketch.y + (Spec.restHeight - hand.height) / 2 + Spec.handLow }
        }
        ScriptAction { script: root.pointed = true }
        PauseAnimation { duration: root.view.openAfter > 0 ? root.view.openAfter * 1000 : Spec.deskPause }
        ScriptAction {
            script: {
                root.said = { from: root.view.openAfter > 0 ? "Opens" : "Opens with a click", text: Pages.shown("islandPage", root.view.islandPage) };
                root.stays = Spec.deskShow;
                root.open = true;
                root.pointed = false;
                stay.restart();
            }
        }
        NumberAnimation { target: hand; property: "opacity"; to: 0; duration: Motion.fade }
    }

    SystemClock {
        id: now
        precision: root.pointed ? SystemClock.Seconds : SystemClock.Minutes
    }

    onKindChanged: play("")
    Component.onCompleted: play("")
    Connections {
        target: Draft
        function onTouch(name: string): void { root.play(name); }
    }
    Timer {
        id: later
        interval: Spec.deskShow
        onTriggered: {
            root.peek = true;
            if (Draft.touched === "islandShape")
                root.windowed = false;
        }
    }
    // closed for a moment, then open for as long as it stays
    Timer {
        id: again
        interval: Spec.deskPause
        onTriggered: { root.open = true; stay.restart(); }
    }
    Timer {
        id: stay
        interval: root.stays
        onTriggered: root.open = false
    }

    pictured: picture !== ""
    caption: off ? low ? "Off · nothing at the bottom" : "Off · nothing at the top"
        : kind === "note" && !view.island ? "The island is off"
        : light ? `Light from ${Pages.say("dayFrom", view.dayFrom)}, ${Pages.say("theme", Draft.base.theme)} from ${Pages.say("dayTo", view.dayTo)}`
        : kind === "warm" ? !view.nightLight ? "Off · the colours stay as they are"
            : `Warmer from ${Pages.say("nightFrom", view.nightFrom)} to ${Pages.say("nightTo", view.nightTo)} · ${Pages.say("nightWarmth", view.nightWarmth)}`
        : kind === "look" ? "The whole shell wears it"
        : kind === "wall" ? (pictures.length === 0 ? `No images in ${Pages.say("wallpaperFolder", view.wallpaperFolder)}`
            : Draft.touched === "wallpaperEvery" && view.wallpaperEvery > 0 ? `Another one every ${Pages.say("wallpaperEvery", view.wallpaperEvery)}`
            : at < 0 ? "" : `${picture.split("/").pop()} · ${at + 1} of ${pictures.length}`)
        : low && ["windowPreviews", "previewAfter"].includes(Draft.touched) ? view.windowPreviews
            ? `The windows of an app show after ${Pages.say("previewAfter", view.previewAfter)}` : "No window previews"
        : low && Draft.touched === "dockShows" ? { all: "Every open app", screen: "The pinned, and what is open on this screen", pinned: "Only the pinned" }[view.dockShows]
        : low && Draft.touched === "shelfLit" ? !view.shelfLit ? "The dock and the corner are plain"
            : view.shelfFloats ? "The dock and the corner have light"
            : clings ? "Plain while they hang from the edge" : "Light while they float, plain where a window makes them hang"
        : low && Draft.touched === "shelfFloats" ? view.shelfFloats ? "They float, also over a window"
            : view.islandShape === "auto" ? "They hang where a window reaches the edge" : clings ? "They hang from the edge" : "They float, like the island"
        : low && Draft.touched === "pillsLinger" ? `Hides ${Pages.say("pillsLinger", view.pillsLinger)} after the pointer leaves`
        : low && view.pillsOff.includes(output) ? `No ${Pages.bottom} on ${output}`
        : low ? { reserve: "Windows stop above it", auto: "Away from a window, back when the pointer rests on the edge",
            off: `The ${Pages.bottom} is off on every screen` }[view.bottomPills]
        : kind === "note" ? ["Stays " + Pages.say("closeAfter", view.closeAfter), "Goes straight to the list", "Not shown, and not kept"][goes]
        : Draft.touched === "breakReminder" && view.breakReminder === 0 ? "No break reminder"
        : gone ? `On ${output} it comes only for what you open`
        : Draft.touched === "openAfter" ? view.openAfter === 0 ? "Opens only with a click" : `Opens after the pointer rests ${Pages.say("openAfter", view.openAfter)} on it`
        : Draft.touched === "islandPage" ? `Opens on ${Pages.say("islandPage", view.islandPage)}`
        : Draft.touched === "momentsOff" && view.momentsOff.includes(Draft.last.about) ? "This one does not show"
        : Draft.touched === "levelFor" ? `Volume and brightness stay ${Pages.say("levelFor", view.levelFor)}`
        : view.islandClean ? "Stays clean · the rest comes beside it"
        : [hangs ? "Hangs from the edge" : "Floats", view.topStrip === "reserve" ? "windows stop below it" : "hides from a window"].join(" · ")
    buttons: [
        Button { icon: "previous"; tip: "Previous wallpaper"; visible: root.kind === "wall" && root.pictures.length > 1; onClicked: root.turn(-1) },
        Button { icon: "next"; tip: "Next wallpaper"; visible: root.kind === "wall" && root.pictures.length > 1; onClicked: root.turn(1) },
        Button {
            text: "Play a notification"
            visible: !root.off && (root.kind === "island" || root.kind === "note")
            enabled: root.view.island && !root.open && !again.running && root.goes === 0
            onClicked: root.notify("", "")
        }
    ]

    back: Item {
        // the whole of a screen, where all of the image has to be seen
        readonly property bool small: root.kind === "wall" && root.view.wallpaperFit === "fit"

        x: (desk.width - width) / 2
        y: small ? 0 : desk.y
        width: small ? height * Screen.width / Math.max(1, Screen.height) : desk.width
        height: small ? root.tall : desk.height

        Rectangle {
            anchors.fill: parent
            color: Livery.bgGround
        }
        Walls.Picture {
            id: wall
            anchors.fill: parent
            path: root.picture
            fit: root.view.wallpaperFit
            change: root.kind === "wall" ? root.view.wallpaperChange : "instant"
            density: Screen.devicePixelRatio
        }
        // about what it does: the real one is not a colour over the screen
        Rectangle {
            anchors.fill: parent
            color: Livery.signalNight
            opacity: root.kind === "warm" && root.view.nightLight ? (Spec.dayWarmth - root.view.nightWarmth) * Spec.warmthPart : 0
            Behavior on opacity { NumberAnimation { duration: Motion.morph } }
        }
    }
    Item {
        id: desk

        property real down: root.low ? 1 : 0
        property real k: Math.min(1, width / Math.max(Spec.deskLeast, bottom.needs)) // the pills, side by side
        Behavior on k { enabled: bottom.there; Morph {} }
        readonly property var ink: Livery.palettes[root.light ? "light" : root.view.theme] ?? Livery.palettes.dark

        width: root.width
        // whole pixels, or what is drawn in parts shows its seams
        height: Math.round(root.kind === "look" ? root.tall : Math.max(root.tall, width * (Screen.height / Math.max(1, Screen.width))))
        y: Math.round(down * (root.tall - height))
        Behavior on down { Morph {} }

        // a window, in the theme you picked
        Rectangle {
            id: window

            readonly property bool covers: !root.view.island || root.view.topStrip === "auto" && !(root.peek && root.view.topReturns === "push")
            readonly property real head: covers ? Spec.deskGap : sketch.shape + Spec.deskGap
            // upright there is room for one that rests under the island, away from the edges
            readonly property bool rests: root.upright && root.kind === "island" && !root.windowed
            readonly property real foot: root.view.shelf && root.view.bottomPills === "reserve"
                ? (Pills.Spec.dockHeight + (root.clings ? 0 : Pills.Spec.edge)) * desk.k + Spec.deskGap : Spec.deskGap

            x: rests ? Spec.restIn : Spec.deskGap
            y: rests ? Spec.restTop : head
            width: parent.width - 2 * x
            height: parent.height - y - (rests ? Spec.restBottom : foot)
            radius: Livery.radiusControl
            color: desk.ink["bg.ground"]
            border.width: Spec.line
            border.color: desk.ink["line.default"]
            opacity: root.windowed || rests ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Motion.fade } }
            Behavior on x { Morph {} }
            Behavior on y { Morph {} }
            Behavior on height { Morph {} }

            component Lines: Column {
                x: Spec.gap
                width: parent.width - 2 * x
                spacing: Livery.spaceControls

                Repeater {
                    model: Spec.deskLines

                    Rectangle {
                        required property real modelData
                        width: parent.width * modelData
                        height: Spec.sampleLine
                        radius: height / 2
                        color: desk.ink["line.default"]
                    }
                }
            }
            Lines { y: window.rests ? Spec.gap : Spec.deskWords }
            Lines { anchors.bottom: parent.bottom; anchors.bottomMargin: Spec.deskWords; visible: !window.rests }
        }

        // off: only where they would be
        component Outline: DashedRim {
            color: Dark.textPrimary
            radius: height / 2
            property bool on: root.off
            opacity: on ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: Motion.fade } }
        }
        Outline {
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.hangs ? 0 : Spec.islandTop
            width: Spec.openWidth
            height: Spec.openHeight
            radius: Spec.openRadius
            on: root.off && !root.low
        }
        Repeater {
            model: root.low ? Spec.offPills : []

            Outline {
                required property int index
                required property int modelData
                x: [Livery.spacePanel, (desk.width - width) / 2, desk.width - width - Livery.spacePanel][index]
                y: desk.height - height - Livery.spaceIconLabel
                width: modelData * desk.k
                height: Livery.sizeHeightTouch * desk.k
                color: Ink.shell.textPrimary // over the window, which follows the theme
            }
        }
        Sketch {
            id: sketch
            // off, it leaves the way it came
            visible: gone < 1
            anchors.horizontalCenter: parent.horizontalCenter
            hangs: root.hangs
            away: root.gone || root.view.topStrip === "auto" && root.windowed && !root.peek
            open: root.open && !root.view.islandClean

            Label {
                anchors.centerIn: parent
                type: Livery.typeTitlePointer
                color: Ink.shell.textPrimary
                opacity: root.open ? 0 : 1
                text: Dates.hour(now.date, root.view.clock === "12") + (root.pointed ? Qt.formatTime(now.date, ":ss") : "")
            }
            Column {
                anchors.centerIn: parent
                width: Spec.openWidth - 2 * Spec.openPadding
                spacing: Livery.spaceChip
                opacity: root.open ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: root.open ? Motion.fade : Motion.delay } }

                Label {
                    type: Livery.typeLabelPointer
                    font.letterSpacing: 0
                    color: Ink.shell.textTertiary
                    text: root.said.from
                }
                Label {
                    width: parent.width
                    elide: Text.ElideRight
                    type: Livery.typeTitlePointer
                    color: Ink.shell.textPrimary
                    text: root.said.text
                }
            }
        }

        // kept clean, what it would say
        Rectangle {
            id: beside
            readonly property bool on: root.open && root.view.islandClean && !root.gone
            property real out: on ? 1 : 0
            Behavior on out { Morph {} }

            z: -1
            x: sketch.x + sketch.width + out * (Spec.besideGap + sketch.ear) - (1 - out) * width
            y: sketch.y
            width: line.width + 2 * Spec.openPadding
            height: Spec.restHeight
            radius: Spec.restRadius
            topLeftRadius: root.hangs ? 0 : radius
            topRightRadius: topLeftRadius
            color: Ink.shell.bgFloat
            opacity: out
            visible: out > 0

            Row {
                id: line
                x: Spec.openPadding
                height: parent.height
                spacing: Livery.spaceControls

                Point { anchors.verticalCenter: parent.verticalCenter; flag: Ink.shell.signalAsk }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    type: Livery.typeCaptionPointer
                    color: Ink.shell.textPrimary
                    text: root.said.text
                }
            }
        }

        BottomSketch {
            id: bottom
            width: parent.width / desk.k
            height: parent.height / desk.k
            scale: desk.k
            transformOrigin: Item.TopLeft
            hangs: root.clings
            up: root.there && !root.off
            named: root.view.showIdentity
            view: root.view
            points: points.running || glance.running || root.peeks
            // as a picture, so that no seam shows where it gets smaller
            layer.enabled: desk.k < 1
            layer.smooth: true
            layer.mipmap: true
        }
        WindowsSketch {
            anchors.horizontalCenter: parent.horizontalCenter
            y: desk.height - (Pills.Spec.dockHeight + 2 * Pills.Spec.edge) * desk.k - height - Spec.deskGap + (1 - shown) * Spec.deskGap
            on: root.peeks && root.low && root.there && !root.off
        }
        // the pointer
        Rectangle {
            id: hand
            width: Spec.hand
            height: Spec.hand
            radius: width / 2
            color: Dark.textPrimary
            border.width: Spec.line
            border.color: Dark.bgGround
            opacity: 0
            visible: opacity > 0
        }
    }

    front: Item {
        id: themed
        anchors.fill: parent
        opacity: root.kind === "look" ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Motion.fade } }

        // two windows in the theme, over the desk
        Sample {
            id: first
            x: Spec.heroPadding
            readonly property real two: Math.min(Spec.samplesTall, root.tall - y - Spec.samplesUnder) - Spec.sampleGap // tall, together
            y: root.upright ? Spec.uprightTop : Spec.sampleTop
            width: other.visible && !root.upright ? (root.width - 2 * x - Spec.sampleGap) * Spec.samplePart : root.width - 2 * x
            height: root.upright ? two * Spec.samplePart : Spec.sampleHeight
            upright: root.upright
            lines: root.upright ? Spec.sampleTallLines.slice(0, height < Spec.samplesWhole ? 3 : undefined) : Spec.sampleLines
            ink: desk.ink
            text: Pages.shown("theme", root.light ? "light" : root.view.theme)
        }
        Sample {
            id: other
            x: root.upright ? first.x : first.x + first.width + Spec.sampleGap
            y: root.upright ? first.y + first.height + Spec.sampleGap : Spec.sampleTop
            width: root.width - x - Spec.heroPadding
            height: root.upright ? first.two - first.height : Spec.sampleHeight
            ink: desk.ink
            lines: Spec.sampleOther
            buttons: false
            visible: root.upright || root.width >= Spec.sampleLeast
        }
    }
}
