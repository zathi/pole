import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.config
import qs.services
import qs.island

// The island on one screen. The window covers the screen and is empty: only the
// near zone takes the pointer, or everything while a click outside closes it.
PanelWindow {
    id: root

    required property ShellScreen modelData

    readonly property string output: modelData.name
    // every measure is for a 1080 px tall screen; portrait uses its shorter side
    readonly property real k: Math.min(modelData.width, modelData.height) / Spec.tall

    // ── what it shows ────────────────────────────────────────────────────
    readonly property Guest guest: Shared.output === output ? Shared.guest : null
    readonly property bool off: Options.off.includes(output) // here it only shows what you open, and what is critical
    readonly property var notice: {
        const now = Moments.current;
        if (now?.output !== output || Startup.playing || Options.corner)
            return null;
        if (off && now.kind !== "critical")
            return null;
        // over a game only what cannot wait, and what you just did
        return under.game && !["critical", "level"].includes(now.kind) ? null : now;
    }
    // kept clean, the island itself has only the one you answer
    property string answering // its key
    readonly property bool beside: Options.clean && !off && notice !== null && notice.key !== answering
    readonly property var owner: beside ? null : notice
    onNoticeChanged: if (notice?.key !== answering) answering = ""
    // what you opened: by a click, a key or a command, or only by resting the pointer
    readonly property bool full: Shared.open === "island" && Shared.output === output
    property bool soft: false // the pointer opened it, so it leaves with the pointer
    readonly property View wanted: guest ? guestView
        : full ? fullView
        : owner?.kind === "notification" ? noteView
        : owner?.kind === "level" ? levelView
        : owner?.kind === "recording" ? recordView
        : owner ? newsView
        : Startup.playing ? startView
        : under.game && Options.on ? gameView
        : restView
    readonly property string wantedKey: wanted.key

    property View shown: Startup.playing ? startView : restView
    property Guest host // the guest inside, kept while it leaves
    property var moment // the moment inside, kept while it leaves
    property bool replying: false

    // not change.running: with reduced motion it ends inside the call that starts it,
    // and what is bound to it never hears that it ended
    property bool changing: false
    readonly property bool resting: shown === restView && !changing
    readonly property bool catching: guest !== null || replying || full

    onFullChanged: if (!full) soft = false
    function openFull(page: string, byPointer: bool): void {
        soft = byPointer;
        Shared.page = page || Moments.page();
        Shared.output = output;
        Shared.open = "island";
    }

    onWantedKeyChanged: {
        if (wanted !== restView)
            unseen = false;
        // whatever just closed, a pointer left there is not waiting for the island
        if (wanted === restView)
            hover.moved = false;
        changing = true;
        // You may be typing already, so a field is there before the next key: with no words
        // to wait for, or for a question from the system, whose answer nothing else may get.
        if (guest?.keyboard && (guest.holds || !shown.content)) {
            change.stop();
            inside.opacity = 0;
            root.swap();
        }
        change.restart();
    }
    function swap(): void {
        replying = false;
        host = guest;
        moment = owner;
        shown = wanted;
    }

    View { id: restView; key: "rest" }
    View {
        id: guestView
        key: "guest " + (root.guest?.name ?? "")
        width: root.host?.width ?? Spec.restWidth
        height: root.host?.height ?? Spec.restHeight
        radius: root.host?.radius ?? Spec.restRadius
        flag: root.host?.flag ?? ""
        content: root.host?.content ?? null
    }
    View {
        id: fullView
        key: "full"
        width: Spec.fullWidth
        height: root.shown === fullView && inside.item?.page !== undefined ? Spec.fullHeightOf(inside.item.page) : Spec.fullHeight
        radius: Spec.fullRadius
        content: FullView {
            wanted: root.full ? Shared.page || Moments.page() : page
            onWantedChanged: if (root.full) Kept.set("page", wanted.split("/")[0])
            onGo: page => Shared.page = page
            onLeave: root.leave()
            colours: root.covered ? Dark : Livery
        }
    }
    // what plays stands on its cover, and so do the parts of the kit in the island
    readonly property bool covered: shown === fullView && inside.item?.page === "music" && Players.available && body.there
    readonly property bool dark: covered
    View {
        id: noteView
        key: "note " + (root.owner?.id ?? "")
        width: Spec.openWidth
        height: Spec.openHeight
        radius: Spec.openRadius
        flag: Notes.critical(root.moment) ? "critical" : "ask"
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
        width: root.pinning ? Spec.glanceWidth : Spec.recordingWidth
        flag: "critical"
        content: RecordView { open: root.pinning }
    }

    View {
        id: newsView
        key: root.owner?.key ?? ""
        width: root.moment?.kind === "charging" ? Spec.newsWidth : root.moment?.kind === "break" ? Spec.breakWidth : Spec.glanceWidth
        flag: root.moment?.kind === "critical" ? "critical" : ""
        content: NewsView { kind: root.moment?.kind ?? ""; what: root.moment?.what }
    }
    View {
        id: startView
        key: "startup"
        width: Spec.startWidth
        content: StartView {}
    }
    View {
        id: gameView
        key: "game"
        width: Spec.gameWidth
        height: Spec.gameHeight
        radius: Spec.gameHeight / 2
        content: Item { GameView { app: under.game ? under.active.app_id : "" } }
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
            script: root.swap()
        }
        PauseAnimation { duration: Motion.delay }
        NumberAnimation { target: inside; property: "opacity"; to: 1; duration: Motion.fade }
        ScriptAction { script: root.changing = false }
    }

    // what a click on it, or Esc, does
    function press(): void {
        if (resting)
            openFull("", false);
        if (shown === newsView)
            leave();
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
    // the same, on what is beside it
    function pressNotice(): void {
        const now = notice;
        const answers = now?.kind === "notification" ? Notes.answers(now.what) : "";
        if (answers === "reply") {
            answering = now.key;
            replies.restart();
            return;
        }
        if (answers === "open")
            Notes.open(now.what).invoke();
        if (now)
            Moments.end(now.key);
    }
    // once the notification is in the island, there is a field to write in
    Timer {
        id: replies
        interval: 2 * Motion.delay + Motion.morph + 1
        onTriggered: if (root.shown === noteView && root.answering !== "") root.replying = true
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
    readonly property bool pinning: beside ? news.hovered : owner !== null && (replying || answering !== "" || (hover.over && ["notification", "recording", "break"].includes(owner.kind)))
    onPinningChanged: Moments.pinned = pinning

    // ── a resting pointer opens it ───────────────────────────────────────
    readonly property bool waits: resting && hover.near && owner === null && Options.openAfter > 0
    property point still // where the pointer stopped
    property real trace: 0
    onWaitsChanged: rest()

    function rest(): void {
        wait.stop();
        trace = 0;
        if (hover.hovered)
            still = hover.at;
        // only a pointer that moved in: not one that was there when it closed
        if (waits && hover.moved)
            wait.start();
    }
    SequentialAnimation {
        id: wait
        PauseAnimation { duration: Options.openAfter }
        // with reduced motion the wait is the same, and nothing runs
        NumberAnimation { target: root; property: "trace"; from: 0; to: 1; duration: Spec.dwell }
        ScriptAction { script: root.openFull("", true) }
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
    readonly property bool mayTurn: (resting || (shown === gameView && !changing)) && !hover.near && hangs !== under.hangs
    onMayTurnChanged: mayTurn ? turn.restart() : turn.stop()
    onHangsChanged: Shared.hanging = Object.assign({}, Shared.hanging, { [output]: hangs })
    Component.onCompleted: hangs = under.hangs

    Timer {
        id: turn
        interval: Spec.settle
        onTriggered: root.hangs = under.hangs
    }

    // ── hidden, to leave the top to a window ─────────────────────────────
    property int peeks: 0
    property bool called: false // for a while, by the pointer, a new workspace or a command
    readonly property bool away: off ? resting : !Options.reserves && under.window && !under.fullscreen
        && resting && !hover.near && !called && !beside && !hover.beside
    // where it does not rest it also does not leave when Pole starts: it was never there
    property bool unseen: off
    readonly property var workspace: under.workspace?.id
    function call(time: int): void {
        called = true;
        calling.interval = time;
        calling.restart();
    }
    onPeeksChanged: if (Moments.here() === output) call(Spec.peekFor)
    onWorkspaceChanged: call(Spec.peekFor)

    // ── turned on or off ─────────────────────────────────────────────────
    // It grows from the edge or goes back into it, once and only for this; when it only
    // hides, it slides. At login it is simply there.
    property bool turning: false
    property real born: 1 // 0 is a line on the edge
    property real words: 1 // the opacity of what is in it
    property bool grown: false // so it does not slide in as well
    property bool waiting: false // what is beside it stays under it for a moment

    // later in the same turn: what asks whether it is off is still being worked out
    onOffChanged: Qt.callLater(growOrGo)
    function growOrGo(): void {
        if (!Shared.started || Motion.reduced || wanted !== restView || !resting && !turning) {
            settle();
            return;
        }
        const hidden = body.gone > 0.5;
        if (off && hidden)
            return;
        growing.stop();
        shrinking.stop();
        turning = true; // and gone is 0 from here
        if (!off && hidden)
            born = words = 0;
        waiting = !off;
        grown = true;
        off ? shrinking.start() : growing.start();
    }
    // something opened while it was leaving: it comes back with that
    onWantedChanged: {
        if (!turning || !off || wanted === restView)
            return;
        shrinking.stop();
        growing.start();
    }
    function settle(): void {
        growing.stop();
        shrinking.stop();
        turning = waiting = false;
        born = words = 1;
    }
    ParallelAnimation {
        id: growing
        onFinished: root.settle()

        Morph { target: root; property: "born"; to: 1 }
        SequentialAnimation {
            PauseAnimation { duration: Motion.delay }
            NumberAnimation { target: root; property: "words"; to: 1; duration: Motion.fade }
        }
        SequentialAnimation {
            PauseAnimation { duration: Motion.ms(Spec.besideAfter) }
            ScriptAction { script: root.waiting = false }
        }
    }
    ParallelAnimation {
        id: shrinking
        onFinished: { root.grown = false; root.settle(); }

        NumberAnimation { target: root; property: "words"; to: 0; duration: Motion.delay }
        SequentialAnimation {
            PauseAnimation { duration: Motion.delay }
            Morph { target: root; property: "born"; to: 0 }
        }
    }

    Timer {
        id: calling
        onTriggered: root.called = false
    }
    Timer {
        interval: Spec.callFor
        running: root.away && !root.off && hover.edge
        // showing up is not a rest on it: it opens after the pointer moves
        onTriggered: { hover.moved = false; root.call(Spec.callOut); }
    }
    Connections {
        target: hover
        function onNearChanged(): void { if (!Options.reserves) root.call(Spec.callOut); }
    }

    // ── the window ───────────────────────────────────────────────────────
    // Where it does not rest it is one pixel: empty and as large as the screen, it costs
    // as much as a full one. It never goes away, so that the first key is not lost.
    readonly property bool needed: !off || wanted !== restView || !resting || turning || body.gone < 1

    screen: modelData
    anchors { top: true; bottom: root.needed; left: root.needed; right: root.needed }
    implicitWidth: 1
    implicitHeight: 1
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {
        item: root.catching ? all : zone
        Region { item: music }
        Region { item: record }
        Region { item: privacy }
        Region { item: news }
    }
    WlrLayershell.namespace: "pole-island"
    // over a fullscreen window only what must be seen there
    WlrLayershell.layer: Shared.output === output && Shared.panels.includes(Shared.open)
        || under.fullscreen && (guest !== null || notice?.kind === "level" || notice?.kind === "critical" || under.game)
        ? WlrLayer.Overlay : WlrLayer.Top
    // A question from the system comes while you may be typing: it takes the keys once it
    // has a field for them, or keeps them from the one before. What you opened takes them
    // at once.
    readonly property bool typed: guest ? guest.keyboard && (!guest.holds || (host?.keyboard ?? false) && inside.item !== null) : replying || full
    WlrLayershell.keyboardFocus: typed ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    // niri sends keys here a moment before Qt takes the window as the one in use, and with
    // nothing in focus Qt drops them. So the field has the focus first.
    onTypedChanged: {
        const page = all.Window.window?.contentItem;
        if (page)
            page.focus = typed;
    }

    Item {
        id: all
        anchors.fill: parent

        HoverHandler {
            id: hover

            readonly property point at: point.position
            property bool moved: false
            // Where it appears is only a start: it may have been there all along,
            // under a surface that closed. A move from there counts. Qt says that it
            // is over before it says where, so the first place that comes is the start.
            property bool placed: false
            onHoveredChanged: moved = placed = false
            onAtChanged: {
                if (!placed) {
                    placed = hovered;
                    root.still = at;
                    return;
                }
                if (Math.hypot(at.x - root.still.x, at.y - root.still.y) < Spec.still * root.k)
                    return;
                moved = true;
                root.rest();
            }

            // the pointer, in the island's own measures, from the body's corner
            readonly property real px: (point.position.x - stage.x) / root.k - body.x
            readonly property real py: point.position.y / root.k - body.y
            readonly property real ear: Spec.ear * body.hang

            function within(margin: real): bool {
                return hovered && px >= -margin - ear && px <= body.width + margin + ear
                    && py <= body.height + margin;
            }
            readonly property bool beside: music.hovered || record.hovered || privacy.hovered || news.hovered
            readonly property bool over: within(0) && py >= 0
            readonly property bool edge: hovered && point.position.y <= Spec.markHeight * root.k
            readonly property bool near: beside || body.gone > 0.5 ? false : root.hangs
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
            // not on the press: closing in the middle of a click loses the next ones
            onReleased: if (!root.guest?.holds) root.leave()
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
                // a game keeps its pointer; hidden, only the edge is ours
                readonly property bool edge: root.away
                readonly property real margin: root.full ? Spec.leaveSlack : root.hangs ? 0 : Spec.near
                x: body.x - margin - hover.ear
                y: 0
                width: root.shown === gameView || root.off && root.away ? 0 : body.width + 2 * (margin + hover.ear)
                height: root.shown === gameView ? 0 : edge ? Spec.markHeight : body.y + body.height + (root.full ? Spec.leaveSlack : root.hangs ? Spec.nearHanging : Spec.near)
            }

            // beside it, and born from under it: before it, so behind it
            Satellite {
                id: music
                side: -1
                body: body
                on: Beside.music && !root.off && !root.waiting && !under.fullscreen && root.shown !== startView
                content: MusicBeside { open: music.hovered }
                onPressed: root.openFull("music", false)
            }
            Satellite {
                id: record
                side: 1
                body: body
                // it starts in the island, and moves here
                on: Beside.recording && !root.off && !root.waiting && !under.fullscreen && root.shown !== startView && root.owner?.kind !== "recording" && root.moment?.kind !== "recording"
                flag: "critical"
                content: RecordView { open: record.hovered; beside: true }
                onPressed: Beside.show()
            }
            Satellite {
                id: privacy
                side: 1
                body: body
                // while someone watches, the ring is in that pill
                on: Privacy.on && !root.off && !root.waiting && !Beside.recording && !under.fullscreen && root.shown !== startView
                content: PrivacyView { open: privacy.hovered }
                onPressed: Shared.show("settings", "privacy")
            }
            // what the island would say, while it is kept clean. A recording has its pill
            Satellite {
                id: news
                side: 1
                body: body
                past: record.visible ? record : privacy.visible ? privacy : null
                on: root.beside && root.notice.kind !== "recording" && root.shown !== startView
                    && (!under.fullscreen || ["level", "critical"].includes(root.notice.kind))
                flag: !root.beside ? "" : Notes.critical(root.notice) ? "critical" : root.notice.kind === "notification" ? "ask" : ""
                content: NoticeBeside { moment: root.notice }
                onPressed: root.pressNotice()
            }

            Rectangle {
                width: Spec.markWidth
                height: Spec.markHeight
                x: (parent.width - width) / 2
                bottomLeftRadius: height
                bottomRightRadius: height
                color: Livery.textTertiary
                opacity: root.off ? 0 : body.gone
                visible: opacity > 0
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
                property real wide: root.shown.width - (root.hangs && root.shown === restView ? 2 * Spec.ear : 0)
                property real tall: root.shown.height
                property real round: root.shown.radius
                width: Spec.bornWidth + (wide - Spec.bornWidth) * root.born
                height: tall * root.born
                radius: Math.min(round, height / 2)
                visible: root.born > 0
                hang: root.hangs ? 1 : 0
                x: (stage.width - width) / 2 + leanX
                y: Spec.top * (1 - hang) * root.born + leanY - gone * (Spec.top + height)
                readonly property real gone: root.turning || root.grown ? 0 : slid
                onSlidChanged: if (slid === 0) root.grown = false
                property real slid: root.away || root.unseen ? 1 : 0
                Behavior on slid { NumberAnimation { duration: Motion.ms(Spec.hideFor) } }
                picture: Players.cover
                pictured: root.covered
                saver: Power.profile === "power saver" && root.shown === restView
                flag: root.shown.flag
                alarm: Notes.critical(root.owner)
                passing: leaning
                trace: Motion.reduced ? 0 : root.trace
                near: Qt.point(Math.max(0, Math.min(width, hover.px)), Math.max(0, Math.min(height, hover.py)))

                Behavior on wide { Morph {} }
                Behavior on tall { Morph {} }
                Behavior on round { Morph {} }
                Behavior on hang { Morph {} }
                Behavior on leanX { NumberAnimation { duration: Motion.fade } }
                Behavior on leanY { NumberAnimation { duration: Motion.fade } }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.press()
                }
                Clock {
                    anchors.centerIn: parent
                    size: Math.max(Spec.clock, Spec.typeMin / root.k)
                    weight: Spec.clockWeight
                    tracking: 0
                    enabled: root.shown === restView
                    opacity: root.shown === restView ? inside.opacity * root.words : 0
                    Behavior on opacity {
                        enabled: !root.turning
                        NumberAnimation { duration: Motion.fade }
                    }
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
            }
        }
    }
}
