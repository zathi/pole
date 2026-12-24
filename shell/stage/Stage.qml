import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.kit as Kit
import qs.center
import qs.stage

// The one window of the Mod panel and of the launcher in tiles, in the middle of the
// screen, over a darker desktop. They share its field, so the first letter turns one into
// the other and nothing is lost. A click outside closes it, and Esc first goes back from
// an open list.
Scope {
    id: root

    required property string name // of the panel, in Shared
    // The launcher, an Act, or null while it has a window of its own: then the two only
    // cross, and typing hands the keyboard over as in mod/TypeAhead.qml
    property Component finder: null
    readonly property bool joined: finder !== null

    // "panel", "finder", "crossing" to that other window, or "". What follows a change reads
    // this one: those under it are told of it one by one.
    readonly property string mode: Shared.open === name ? "panel" : Shared.open !== "launcher" ? ""
        : joined ? "finder" : "crossing"
    readonly property bool panel: mode === "panel"
    readonly property bool finding: mode === "finder"
    readonly property bool leaving: mode === "crossing"
    readonly property bool open: panel || finding
    readonly property bool held: open || !joined && Shared.handing

    // By Mod, only once the keys are heard: see Shared.heard
    readonly property bool wanted: finding || panel && Shared.heard
    property bool built: false
    onWantedChanged: if (wanted) built = true

    property string last // the mode before this one
    property bool crossed: false // the panel comes back from the launcher's own window
    property bool typed: false // the launcher came by typing on the panel
    onModeChanged: {
        if (mode === "panel" || mode === "finder")
            Shared.chosen = false;
        crossed = mode === "panel" && last === "crossing";
        typed = mode === "finder" && last === "panel";
        last = mode;
    }

    LazyLoader {
        active: root.built

        PanelWindow {
            id: window

            property bool grows: root.finding // the launcher's text, see kit/TextSize.qml

            // Its turn with the keyboard: from the first Tab or list of the panel, or once the
            // launcher has it. Until then Catcher does: a letter typed while the keyboard moves
            // would be lost. Not on a press: a click is lost now and then when the keyboard
            // moves in the middle of it.
            property bool mine: false
            // what is typed in a list is for the panel: a network's password must never
            // reach the launcher
            readonly property bool listed: root.panel && board.listed
            onListedChanged: if (listed && !mine) Shared.reached(0)

            readonly property real side: screen ? Math.min(screen.width, screen.height) / Spec.design : 1
            readonly property real k: Math.min(side, (page.width - 2 * Spec.edge * side) / desk.width,
                (page.height - 2 * Spec.edge * side) / desk.height)

            screen: Quickshell.screens.find(s => s.name === Shared.output) ?? Quickshell.screens[0]
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.namespace: "pole-mod"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: root.held && mine ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            mask: Region { item: root.open ? page : null }

            // ── what shows ───────────────────────────────────────────────
            property bool up: false
            property int lag: 0 // before it goes, after a choice
            property bool finds: false // which of the two; it stays so while it closes
            readonly property Act act: finds && finder.item ? finder.item : board

            function follow(): void {
                if (root.mode === "panel" || root.mode === "finder") {
                    const last = act;
                    finds = root.mode === "finder";
                    act.anchor = undefined;
                    lag = 0;
                    const turned = up && last !== act;
                    if (turned) {
                        last.go();
                        act.come(Kit.Spec.tail);
                    } else if (!up) {
                        up = true;
                        const wait = root.crossed ? 0 : Kit.Spec.lead * (1 - pieces.grown);
                        if (root.crossed)
                            pieces.grown = pieces.split = 1; // it fades in whole
                        else
                            pieces.open();
                        if (last !== act)
                            last.go();
                        head.come(wait);
                        act.come(wait);
                    }
                } else if (up) {
                    lag = root.mode === "" && act.anchor ? Kit.Spec.lead : 0;
                    up = false;
                    if (root.mode === "crossing")
                        return; // it fades out whole
                    head.go(lag);
                    act.go(lag);
                    pieces.close(act.anchor, lag);
                }
            }
            function finish(from: Act): void {
                Shared.chosen = from.anchor !== undefined;
                Shared.hide(Shared.open);
            }
            function spent(): void {
                if (!root.held && !up && !pieces.moving && !fading.running)
                    root.built = false;
            }
            Component.onCompleted: {
                take();
                follow();
            }

            // ── the keyboard ─────────────────────────────────────────────
            property int frames: 0

            function take(): void {
                if (root.mode === "finder") {
                    if (Shared.handing) {
                        frames = 0;
                        Shared.heir = head.field;
                    } else {
                        mine = true;
                        disown();
                    }
                    head.field.forceActiveFocus();
                } else {
                    disown();
                    if (root.mode === "panel") {
                        head.field.start();
                        head.field.forceActiveFocus();
                    }
                }
            }
            function disown(): void {
                if (Shared.heir === head.field)
                    Shared.heir = null;
            }
            Component.onDestruction: {
                disown();
                Shared.seated = false;
            }
            Binding {
                target: Shared
                property: "seated"
                value: root.open && window.mine
            }
            Connections {
                target: root
                function onModeChanged(): void {
                    window.take();
                    window.follow();
                }
                function onHeldChanged(): void {
                    if (root.held)
                        return;
                    window.mine = false;
                    Qt.callLater(window.spent);
                }
            }
            Connections {
                target: Shared
                function onHandingChanged(): void { if (root.mode === "finder") window.take(); }
                // from Catcher, until the keys come straight to the field
                function onTyped(erased: int, more: string): void {
                    if (!root.joined || !Shared.handing)
                        return;
                    const field = head.field;
                    field.sent = (erased < 0 ? "" : field.text.slice(0, field.text.length - erased)) + more;
                    field.text = field.sent;
                }
                function onReached(way: int): void {
                    if (!root.panel || window.mine)
                        return;
                    window.mine = true;
                    if (way !== 0) {
                        Modality.keys = true; // the ring shows from the first Tab
                        head.field.nextItemInFocusChain(way > 0).forceActiveFocus();
                    }
                }
            }
            Connections {
                target: root.finding && Shared.handing ? page.Window.window : null
                function onFrameSwapped(): void {
                    if (++window.frames === 2)
                        Shared.drawn = true;
                }
            }
            Connections {
                target: head.field
                // nothing left of what was typed on the panel
                function onTextChanged(): void {
                    if (root.mode === "finder" && root.typed && head.field.text === "")
                        Shared.show(root.name, "");
                }
            }
            Shortcut { // before the field has it, which closes the panel
                sequence: "Escape"
                enabled: window.listed
                onActivated: board.back()
            }

            // ── the picture ──────────────────────────────────────────────
            Item {
                id: page
                anchors.fill: parent
                opacity: window.up || !root.leaving ? 1 : 0
                Keys.onEscapePressed: Shared.hide(Shared.open)

                Behavior on opacity {
                    NumberAnimation {
                        id: fading
                        duration: window.up ? Motion.fade : Motion.delay
                        onRunningChanged: if (!running) Qt.callLater(window.spent)
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: Dark.bgPanel
                    opacity: !window.up && !root.leaving ? 0 : Livery.theme === "light" ? Spec.scrimLight : Spec.scrim
                    Behavior on opacity {
                        SequentialAnimation {
                            PauseAnimation { duration: Motion.ms(window.lag) }
                            NumberAnimation { duration: Motion.fade }
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    // on release: closed on the press, niri loses the next clicks on the dock
                    // until the pointer moves
                    onReleased: Shared.hide(Shared.open)
                }

                Item {
                    id: desk

                    readonly property Act act: window.act
                    readonly property alias pieces: pieces
                    readonly property bool still: window.up && !pieces.moving
                    readonly property alias field: head.field
                    readonly property bool typed: root.typed

                    anchors.centerIn: parent
                    width: board.plan.width
                    height: board.plan.height
                    scale: window.k

                    MouseArea { // between two tiles is not outside
                        width: parent.width
                        height: Math.max(...pieces.tiles.map(t => t.y + t.height))
                    }
                    Pieces {
                        id: pieces
                        anchors.fill: parent
                        gap: Spec.gap
                        fixed: window.act.sliding
                        elevation: Spec.elevation(Livery.theme === "light")
                        tiles: [{ key: "field", x: 0, y: 0, width: desk.width, height: Spec.search }, ...window.act.rects]
                        onClosed: Qt.callLater(window.spent)
                    }
                    Act {
                        id: head
                        readonly property alias field: search.field
                        stage: desk
                        here: true
                        enabled: window.up

                        Field {
                            id: search
                            act: head
                            key: "field"
                            place: [0, 0, desk.width, Spec.search]
                            name: root.name
                            stays: root.joined
                            hint: window.act.hint
                            busy: window.act.busy
                            first: root.finding ? window.act.keys : null
                            served: root.open && !window.mine
                        }
                    }
                    Board {
                        id: board
                        stage: desk
                        here: window.up && window.act === this
                        page: root.panel ? Shared.page : kept
                        property string kept // the list stays while the panel goes
                        onPageChanged: if (root.panel) kept = board.page
                        onDone: window.finish(this)
                        onTyped: letter => {
                            head.field.forceActiveFocus();
                            head.field.insert(head.field.length, letter);
                        }
                    }
                    // there before the first letter, but after the panel has opened
                    Loader {
                        id: finder
                        property bool due: false
                        readonly property bool still: desk.still
                        onStillChanged: if (still) due = true
                        active: root.finding || root.joined && due
                        asynchronous: !root.finding
                        sourceComponent: root.finder
                        onLoaded: item.stage = desk
                        Binding {
                            target: finder.item
                            property: "here"
                            value: window.up && window.act === finder.item
                        }
                        Connections {
                            target: finder.item
                            function onDone(): void { window.finish(finder.item); }
                        }
                    }
                }
            }
        }
    }
}
