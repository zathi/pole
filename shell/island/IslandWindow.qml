import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.island

// The island on one screen. The window covers the screen and is empty: only the
// near zone takes the pointer, or everything while a click outside closes it.
PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property bool dark: true // black in every theme: the kit inside follows

    readonly property string output: modelData.name
    // every measure is for a 1080 px tall screen; portrait uses its shorter side
    readonly property real k: Math.min(modelData.width, modelData.height) / Spec.tall

    // ── what it shows ────────────────────────────────────────────────────
    readonly property Guest guest: Shared.output === output ? Shared.guest : null
    readonly property var owner: Moments.current?.output === output ? Moments.current : null
    // what you opened: by a click, a key or a command, or only by resting the pointer
    readonly property bool full: Shared.open === "island" && Shared.output === output
    property bool soft: false // the pointer opened it, so it leaves with the pointer
    property bool touched: false // and it takes the keyboard once you click it
    readonly property View wanted: guest ? guestView
        : full ? fullView
        : owner?.kind === "notification" ? noteView
        : owner?.kind === "level" ? levelView
        : owner?.kind === "recording" ? recordView
        : restView
    readonly property string wantedKey: wanted.key

    property View shown: restView
    property Guest host // the guest inside, kept while it leaves
    property var moment // the moment inside, kept while it leaves
    property bool replying: false

    readonly property bool resting: shown === restView && !change.running
    readonly property bool catching: guest !== null || replying || (full && !soft)

    onFullChanged: if (!full) soft = touched = false
    function openFull(page: string, byPointer: bool): void {
        soft = byPointer;
        Shared.page = page;
        Shared.output = output;
        Shared.open = "island";
    }

    onWantedKeyChanged: change.restart()

    View { id: restView; key: "rest" }
    View {
        id: guestView
        key: "guest " + (root.guest?.name ?? "")
        width: root.host?.width ?? Spec.restWidth
        height: root.host?.height ?? Spec.restHeight
        radius: root.host?.radius ?? Spec.restRadius
        content: root.host?.content ?? null
    }
    View {
        id: fullView
        key: "full"
        width: Spec.fullWidth
        height: root.shown === fullView && inside.item?.page === "music" ? Spec.fullHeightNow : Spec.fullHeight
        radius: Spec.fullRadius
        content: FullView {
            wanted: root.full ? Shared.page || "space" : page
            onGo: page => Shared.page = page
            onLeave: root.leave()
        }
    }
    View {
        id: noteView
        key: "note " + (root.owner?.id ?? "")
        width: Spec.openWidth
        height: Spec.openHeight
        radius: Spec.openRadius
        flag: "ask"
        content: NoteView {
            note: root.moment?.kind === "notification" ? root.moment.what : null
            replying: root.replying
            onDone: root.leave()
        }
    }
    View {
        id: levelView
        key: "level " + (root.owner?.what ?? "")
        width: Spec.glanceWidth
        content: LevelView { what: root.moment?.kind === "level" ? root.moment.what : "volume" }
    }

    View {
        id: recordView
        key: "recording"
        // the pointer on it: a step wider, with who it is
        width: root.pinning ? Spec.glanceWidth : Spec.restWidth
        flag: "critical"
        content: RecordView { open: root.pinning }
    }

    // Shape first, words second: the old words leave, the shape moves, the new
    // words arrive. From rest there are no words to wait for.
    SequentialAnimation {
        id: change

        NumberAnimation {
            target: inside
            property: "opacity"
            to: 0
            duration: inside.opacity > 0 && root.shown.content ? Motion.delay : 0
        }
        ScriptAction {
            script: {
                root.replying = false;
                root.host = root.guest;
                root.moment = root.owner;
                root.shown = root.wanted;
            }
        }
        PauseAnimation { duration: Motion.delay }
        NumberAnimation { target: inside; property: "opacity"; to: 1; duration: Motion.fade }
    }

    // what a click on it, or Esc, does
    function press(): void {
        if (resting)
            openFull("space", false);
        if (shown !== noteView || !moment)
            return;
        const note = moment.what;
        const answers = Notes.answers(note);
        if (answers === "reply")
            replying = true;
        else {
            if (answers === "open")
                Notes.open(note).invoke();
            leave();
        }
    }
    function leave(): void {
        if (guest)
            guest.dismissed();
        else if (full)
            Shared.hide("island");
        else if (moment)
            Moments.end(moment.key);
    }

    // the clock stops while you read it or answer it
    readonly property bool pinning: owner !== null && (replying || (hover.over && ["notification", "recording"].includes(owner.kind)))
    onPinningChanged: Moments.pinned = pinning

    // ── a resting pointer opens it ───────────────────────────────────────
    readonly property bool waits: resting && hover.near && owner === null
    property point still // where the pointer stopped
    property real trace: 0
    onWaitsChanged: rest()

    function rest(): void {
        wait.stop();
        trace = 0;
        still = hover.at;
        // only a pointer that moved in: not one that was there when it closed
        if (waits && hover.moved)
            wait.start();
    }
    SequentialAnimation {
        id: wait
        PauseAnimation { duration: Spec.stillFor }
        // with reduced motion the wait is the same, and nothing runs
        NumberAnimation { target: root; property: "trace"; from: 0; to: 1; duration: Spec.dwell }
        ScriptAction { script: root.openFull("space", true) }
    }
    Timer {
        interval: Spec.leaveFor
        running: root.full && root.soft && !hover.within(Spec.leaveSlack) && !hover.beside
        onTriggered: Shared.hide("island")
    }

    // ── its shape on the screen ──────────────────────────────────────────
    Under {
        id: under
        output: root.output
        screenWidth: root.modelData.width
        screenHeight: root.modelData.height
        k: root.k
    }

    property bool hangs: false
    readonly property bool mayTurn: resting && !hover.near && hangs !== under.hangs
    onMayTurnChanged: mayTurn ? turn.restart() : turn.stop()
    onHangsChanged: Shared.hanging = Object.assign({}, Shared.hanging, { [output]: hangs })
    Component.onCompleted: hangs = under.hangs

    Timer {
        id: turn
        interval: Spec.settle
        onTriggered: root.hangs = under.hangs
    }

    // ── the window ───────────────────────────────────────────────────────
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {
        item: root.catching ? all : zone
        Region { item: music }
        Region { item: record }
    }
    WlrLayershell.namespace: "pole-island"
    // over a fullscreen window only what must be seen there
    WlrLayershell.layer: under.fullscreen && (guest !== null || owner?.kind === "level" || owner?.kind === "critical")
        ? WlrLayer.Overlay : WlrLayer.Top
    WlrLayershell.keyboardFocus: guest?.keyboard || replying || (full && (!soft || touched)) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Item {
        id: all
        anchors.fill: parent

        HoverHandler {
            id: hover

            readonly property point at: point.position
            property bool moved: false
            onAtChanged: {
                if (Math.hypot(at.x - root.still.x, at.y - root.still.y) < Spec.still * root.k)
                    return;
                moved = true;
                root.rest();
            }
            onHoveredChanged: if (!hovered) moved = false

            // the pointer, in the island's own measures, from the body's corner
            readonly property real px: (point.position.x - stage.x) / root.k - body.x
            readonly property real py: point.position.y / root.k - body.y
            readonly property real ear: Spec.ear * body.hang

            function within(margin: real): bool {
                return hovered && px >= -margin - ear && px <= body.width + margin + ear
                    && py <= body.height + margin;
            }
            readonly property bool beside: music.hovered || record.hovered
            readonly property bool over: within(0) && py >= 0
            readonly property bool near: beside ? false : root.hangs
                ? within(0) || (hovered && px >= -ear && px <= body.width + ear && py <= body.height + Spec.nearHanging)
                : within(Spec.near)
        }

        Rectangle {
            anchors.fill: parent
            color: Dark.bgFloat
            opacity: root.guest?.dims ?? 0
            Behavior on opacity { NumberAnimation { duration: Motion.fade } }
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.catching
            onPressed: if (!root.guest?.holds) root.leave()
        }

        // laid out for a 1080 px tall screen, then scaled as one
        Item {
            id: stage

            width: root.width / root.k
            height: root.height / root.k
            scale: root.k
            transformOrigin: Item.TopLeft

            Item {
                id: zone
                readonly property real margin: root.full ? Spec.leaveSlack : root.hangs ? 0 : Spec.near
                x: body.x - margin - hover.ear
                y: 0
                width: body.width + 2 * (margin + hover.ear)
                height: body.y + body.height + (root.full ? Spec.leaveSlack : root.hangs ? Spec.nearHanging : Spec.near)
            }

            // beside it, and born from under it: before it, so behind it
            Satellite {
                id: music
                side: -1
                body: body
                on: Beside.music && !under.fullscreen
                content: MusicBeside { open: music.hovered }
                onPressed: root.openFull("music", false)
            }
            Satellite {
                id: record
                side: 1
                body: body
                // it starts in the island, and moves here
                on: Beside.recording && !under.fullscreen && root.owner?.kind !== "recording" && root.moment?.kind !== "recording"
                flag: "critical"
                content: RecordView { open: record.hovered; beside: true }
                onPressed: Beside.show()
            }

            Body {
                id: body

                // a passing pointer pulls it a little
                readonly property bool leaning: hover.near && root.resting && !Motion.reduced
                readonly property point pull: {
                    if (!leaning)
                        return Qt.point(0, 0);
                    const x = hover.px - width / 2, y = hover.py - height / 2;
                    const far = Math.max(1, Math.hypot(x, y));
                    // hanging, it cannot leave the edge
                    return Qt.point(x / far * Spec.lean, root.hangs ? 0 : y / far * Spec.lean);
                }
                property real leanX: pull.x
                property real leanY: pull.y

                // at rest a notch is as wide as the pill, ears included
                width: root.shown.width - (root.hangs && root.shown === restView ? 2 * Spec.ear : 0)
                height: root.shown.height
                radius: root.shown.radius
                hang: root.hangs ? 1 : 0
                x: (stage.width - width) / 2 + leanX
                y: Spec.top * (1 - hang) + leanY
                flag: root.shown.flag
                alarm: root.owner?.kind === "critical"
                passing: leaning
                trace: Motion.reduced ? 0 : root.trace
                near: Qt.point(Math.max(0, Math.min(width, hover.px)), Math.max(0, Math.min(height, hover.py)))

                Behavior on width { Morph {} }
                Behavior on height { Morph {} }
                Behavior on radius { Morph {} }
                Behavior on hang { Morph {} }
                Behavior on leanX { NumberAnimation { duration: Motion.fade } }
                Behavior on leanY { NumberAnimation { duration: Motion.fade } }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.press()
                }
                Clock {
                    anchors.centerIn: parent
                    opacity: root.shown === restView && hover.near ? inside.opacity : 0
                    Behavior on opacity { NumberAnimation { duration: Motion.fade } }
                }
                FocusScope {
                    anchors.fill: parent
                    clip: true
                    focus: true
                    Keys.onEscapePressed: root.leave()

                    Loader {
                        id: inside
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: root.shown.width
                        height: root.shown.height
                        focus: true
                        sourceComponent: root.shown.content
                        onLoaded: item.focus = true
                    }
                }
                // sees every press on the island and takes none of them
                Item {
                    anchors.fill: parent
                    PointHandler { onActiveChanged: if (active) root.touched = true }
                }
            }
        }
    }
}
