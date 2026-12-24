import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.launcher
import "calc.js" as Calc

// The launcher: what is typed, what it finds, what is selected and what the keys do.
// How it looks is in ListLook.qml, one piece, or TileLook.qml, a tile for each group.
FocusScope {
    id: root

    property alias query: input.text
    property alias cursor: input.cursorPosition
    readonly property alias field: input
    readonly property alias sum: sum
    property string picked // the selected result's key; "" is the first
    property int pin: -1 // the selected pinned app, or -1
    property bool ctrl: false
    property bool low: false // over the dock: the results on top, the field under them

    readonly property string sign: Search.prefix(query)
    readonly property string words: Search.words(query)
    readonly property bool pinning: query.trim() === "" && Apps.pinned.length > 0
    readonly property var results: held ?? Search.results(query)
    readonly property int current: Math.max(0, results.findIndex(r => r.key === picked))
    readonly property var result: pin >= 0 ? pinned : results[current] ?? null
    readonly property var pinned: pin >= 0 && Apps.pinned[pin] ? Search.appResult(Apps.pinned[pin]) : null
    readonly property int offset: pinning ? Apps.pinned.length : 0
    readonly property bool summing: sign === "="
    property int back: -1 // which past sum is on show
    readonly property bool nothing: results.length === 0 || results[0].key === "web"

    // the selected one is a picture among others beside it, so ← and → move too
    readonly property bool tiled: Options.tiles && pin < 0 && result?.picture !== undefined
    readonly property bool grouped: results.some(r => r.group !== results[0].group)

    property Item marked // the selected result's row

    // What was opened, until the launcher is gone: a result's key, "pin" or "sum". What
    // is listed stays as it was, and only its own row and the field are left at the end.
    property string chosen
    property var held: null
    property real middle: -1 // of what was opened, from the top; the shape folds there
    property real others: 1 // how much of the rest is left
    property real last: 1 // and of what was opened

    // why there is nothing to show
    readonly property string message: sign === "/" && !Files.available ? Files.why
        : sign === "@" && words === "" ? Niri.why || "No open windows"
        : sign === "/" && words.length < Spec.fileLetters ? "Type the name of a file"
        : Files.looking ? "Searching" : `No matches for “${words}”`

    signal went(int i) // to a result, or to the pinned apps with -1: keep it in view

    signal done // something was opened: close, and start clean next time

    function pick(i: int): void {
        select(i);
        went(i);
    }
    function pickPin(i: int): void {
        pin = Math.max(0, Math.min(Apps.pinned.length - 1, i));
        went(-1);
    }
    function select(i: int): void {
        pin = -1;
        picked = results[i].key;
    }
    function row(): var {
        return pin < 0 && marked?.result?.key === result?.key ? marked : null;
    }
    // the pinned apps are one line, before the first result and after the last
    function move(by: int): void {
        const last = results.length - 1;
        if (tiled) {
            // to the picture above or below, and out of them from the first line and the last
            const ends = groupOf(current), next = current + by * Spec.tileAcross;
            const line = i => Math.floor((i - ends.from) / Spec.tileAcross);
            if (next >= ends.from && line(current) + by <= line(ends.to)) {
                pick(Math.min(next, ends.to));
                return;
            }
            const out = by > 0 ? ends.to + 1 : ends.from - 1;
            if (pinning && (out < 0 || out > last))
                pickPin(0);
            else
                pick((out + last + 1) % (last + 1));
        } else if (pin >= 0) {
            if (last >= 0)
                pick(by > 0 ? 0 : last);
        } else if (pinning && (last < 0 || current + by < 0 || current + by > last)) {
            pickPin(0);
        } else if (last >= 0) {
            pick((current + by + last + 1) % (last + 1));
        }
    }
    // the first and the last of what is listed with it
    function groupOf(i: int): var {
        let from = i, to = i;
        while (from > 0 && results[from - 1].group === results[i].group)
            from--;
        while (to < results.length - 1 && results[to + 1].group === results[i].group)
            to++;
        return { from, to };
    }
    // to the first row of the next group, or of the one before
    function jump(by: int): void {
        if (pin >= 0) {
            move(by);
            return;
        }
        const firsts = results.map((r, i) => i).filter(i => i === 0 || results[i].group !== results[i - 1].group);
        const at = firsts.filter(i => i <= current).length - 1;
        if (pinning && (at + by < 0 || at + by >= firsts.length)) {
            pickPin(0);
            return;
        }
        if (firsts.length === 0)
            return;
        pick(firsts[(at + by + firsts.length) % firsts.length]);
    }
    function remember(key: string): void {
        if (/^(app|file):/.test(key))
            Memory.add(key);
    }
    // it is on its way out, and what was opened does not wait for that
    function leave(what: string): void {
        held = results;
        chosen = what;
        middle = look.item.middleOf(what);
        going.restart();
        done();
    }
    // opened again before it was gone
    function renew(): void {
        going.stop();
        others = last = 1;
        middle = -1;
        chosen = "";
        held = null;
    }
    function open(result: var): void {
        if (!result?.run || result.hold || chosen !== "")
            return;
        leave(pin >= 0 ? "pin" : result.key);
        remember(result.key);
        result.run();
    }
    // held long enough
    function confirm(result: var): void {
        if (chosen !== "")
            return;
        leave(result.key);
        result.run();
    }
    function openNumber(n: int): void {
        if (pinning && n <= offset)
            openPin(n - 1);
        else if (n - offset <= results.length)
            use(n - offset - 1);
    }
    function openPin(i: int): void {
        pin = i;
        open(pinned);
    }
    // a click or a number: opens it, or selects what is not opened with one press
    function use(i: int): void {
        pick(i);
        if (!results[i].dial)
            open(results[i]);
    }

    // the answer goes to the clipboard, and with paste to the window too
    function answer(paste: bool): void {
        if (!sum.ready || chosen !== "")
            return;
        const text = sum.bare;
        Sums.keep(words, sum.result.value);
        leave("sum");
        Paster.copy(text);
        if (paste)
            Paster.paste();
    }
    function recall(by: int): void {
        const next = Math.max(-1, Math.min(Sums.past.length - 1, back + by));
        if (next === back)
            return;
        query = "=" + (Sums.past[next] ?? "");
        back = next;
    }

    focus: true
    implicitHeight: look.implicitHeight
    onQueryChanged: { picked = ""; pin = -1; back = -1; }
    onPinningChanged: if (!pinning) pin = -1

    SequentialAnimation {
        id: going
        NumberAnimation { target: root; property: "others"; to: 0; duration: Motion.delay }
        NumberAnimation { target: root; property: "last"; to: 0; duration: Motion.delay }
    }

    Binding {
        target: Files
        property: "query"
        value: root.sign === "/" || root.sign === "" && !Options.out.includes("files") ? root.words : ""
    }

    Solution {
        id: sum
        sum: root.summing ? root.words : ""
    }
    QueryInput {
        id: input
        parent: look.item?.slot ?? root // where this look has its field
        onParentChanged: {
            if (!parent || !look)
                return; // it is closing
            look.focus = true; // a loader is a focus scope
            focus = true;
        }
        anchors.left: parent?.left
        anchors.right: parent?.right
        anchors.verticalCenter: parent?.verticalCenter
        placeholder: "Apps, files, settings, actions"
        served: Shared.handing
        readOnly: root.chosen !== ""
        size: Options.tiles ? Spec.tileField : Kit.Spec.paletteText
        faint: Options.tiles ? Livery.textSecondary : Livery.textTertiary

        // × ÷ − √ as they are typed
        onTextEdited: {
            if (!root.summing)
                return;
            const nice = Calc.pretty(text, cursorPosition);
            if (nice.text === text)
                return;
            text = nice.text;
            cursorPosition = nice.cursor;
        }
        Keys.onPressed: event => {
            Modality.keys = true;
            Shared.struck();
            const ctrl = event.modifiers & Qt.ControlModifier;
            const shift = event.modifiers & Qt.ShiftModifier;
            const enter = event.key === Qt.Key_Return || event.key === Qt.Key_Enter;
            event.accepted = true;

            if (root.chosen !== "") {
                // it is leaving
            } else if (event.key === Qt.Key_Control) {
                root.ctrl = true;
            } else if (root.summing && enter) {
                if (!event.isAutoRepeat)
                    root.answer(shift !== 0);
            } else if (root.summing && event.key === Qt.Key_Up) {
                root.recall(1);
            } else if (root.summing && event.key === Qt.Key_Down) {
                root.recall(-1);
            } else if (event.key === Qt.Key_Up) {
                root.move(-1);
            } else if (event.key === Qt.Key_Down) {
                root.move(1);
            } else if (event.key === Qt.Key_Tab) {
                root.jump(1);
            } else if (event.key === Qt.Key_Backtab) {
                root.jump(-1);
            } else if (enter && event.isAutoRepeat) {
                // a held key opens nothing twice
            } else if (enter && root.result?.hold) {
                root.row()?.press();
            } else if (enter && ctrl) {
                if (root.result?.other?.())
                    root.leave(root.pin >= 0 ? "pin" : root.result.key);
                else
                    root.open(root.result);
            } else if (enter) {
                root.open(root.result);
            } else if (ctrl && event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
                root.openNumber(event.key - Qt.Key_0);
            } else if (!ctrl && root.pin >= 0 && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
                root.pickPin(root.pin + (event.key === Qt.Key_Right ? 1 : -1));
            } else if (!ctrl && root.tiled && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
                const ends = root.groupOf(root.current);
                root.pick(Math.max(ends.from, Math.min(ends.to, root.current + (event.key === Qt.Key_Right ? 1 : -1))));
            } else if (!ctrl && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
                event.accepted = root.row()?.turn(event.key === Qt.Key_Right, shift) ?? false;
            } else {
                event.accepted = false;
            }
        }
        Keys.onReleased: event => {
            if (event.key === Qt.Key_Control)
                root.ctrl = false;
            if (!event.isAutoRepeat)
                root.row()?.letGo();
            event.accepted = false;
        }
        onActiveFocusChanged: if (!activeFocus) root.ctrl = false

        // where a letter starts; reading contentWidth asks again when the text changes
        function at(i: int): real {
            return contentWidth > 0 ? positionToRectangle(i).x : 0;
        }
        // what is still missing, and the brackets around the caret
        readonly property var pair: root.summing ? Calc.pair(text, cursorPosition) : null
        Label {
            id: ghosts
            x: input.at(input.length)
            anchors.verticalCenter: parent.verticalCenter
            font.pixelSize: input.font.pixelSize
            font.letterSpacing: 0
            color: Livery.textDisabled
            text: root.summing ? ")".repeat(sum.result.ghosts) : ""
        }
        Repeater {
            model: input.pair ?? []

            Rectangle {
                required property int modelData
                x: input.at(modelData < 0 ? input.length : modelData)
                y: input.height - height
                width: modelData < 0 ? ghosts.implicitWidth / Math.max(1, ghosts.text.length) : input.at(modelData + 1) - x
                height: Kit.Spec.focusLine
                color: Livery.signalSelect
            }
        }
    }

    Loader {
        id: look
        width: parent.width
        sourceComponent: Options.tiles ? tiles : list
    }
    Component {
        id: list
        ListLook { view: root }
    }
    Component {
        id: tiles
        TileLook { view: root }
    }
}
