import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.launcher
import "calc.js" as Calc

// What the island shows while it is the launcher.
FocusScope {
    id: root

    property alias query: input.text
    property alias cursor: input.cursorPosition
    readonly property alias field: input
    property string picked // the selected result's key; "" is the first
    property int pin: -1 // the selected pinned app, or -1
    property bool ctrl: false
    property bool low: false // over the dock: the results on top, the field under them
    property bool arriving: true // the rows come in after the island has its size

    readonly property string sign: Search.prefix(query)
    readonly property string words: Search.words(query)
    readonly property bool pinning: query.trim() === "" && Apps.pinned.length > 0
    readonly property var results: Search.results(query)
    readonly property int current: Math.max(0, results.findIndex(r => r.key === picked))
    readonly property var result: pin >= 0 ? pinned : results[current] ?? null
    readonly property var pinned: pin >= 0 && Apps.pinned[pin] ? Search.appResult(Apps.pinned[pin]) : null
    readonly property int offset: pinning ? Apps.pinned.length : 0
    readonly property bool summing: sign === "="
    property int back: -1 // which past sum is on show
    readonly property bool nothing: results.length === 0 || results[0].key === "web"

    readonly property bool grouped: results.some(r => r.group !== results[0].group)

    property Item marked // the selected result's row

    signal done // something was opened: close, and start clean next time

    function pick(i: int): void {
        select(i);
        // the first shows what is above it, and the last what is below
        const slot = rows.itemAt(i), top = i === 0 && !pinning ? 0 : body.y + slot.y;
        reveal(top, i === results.length - 1 ? list.contentHeight : body.y + slot.y + slot.height);
    }
    function pickPin(i: int): void {
        mark.gliding = true;
        pin = Math.max(0, Math.min(Apps.pinned.length - 1, i));
        reveal(0, 0);
    }
    function select(i: int): void {
        mark.gliding = true;
        pin = -1;
        picked = results[i].key;
    }
    // each step from where the last one was going
    function reveal(top: real, bottom: real): void {
        const from = scroll.running ? scroll.to : list.contentY;
        const to = Math.max(0, top < from ? top : Math.max(from, bottom - list.height));
        if (to === from)
            return;
        scroll.stop();
        scroll.to = to;
        scroll.start();
    }
    function row(): var {
        return pin < 0 ? rows.itemAt(current)?.row.item ?? null : null;
    }
    // the pinned apps are one line, before the first result and after the last
    function move(by: int): void {
        const last = results.length - 1;
        if (pin >= 0) {
            if (last >= 0)
                pick(by > 0 ? 0 : last);
        } else if (pinning && (last < 0 || current + by < 0 || current + by > last)) {
            pickPin(0);
        } else if (last >= 0) {
            pick((current + by + last + 1) % (last + 1));
        }
    }
    // the item under the pointer, once the pointer itself moves: not when the list
    // moves under it, nor where it already was when this opened
    function point(at: point): void {
        const p = list.contentItem.mapFromItem(list, at.x, at.y);
        if (pinning) {
            const x = p.x - body.x - pins.x - pins.row.x, y = p.y - body.y - pins.y - pins.row.y;
            const plate = y >= 0 && y < pins.row.height ? pins.row.childAt(x, y) : null;
            for (let i = 0; plate && i < Apps.pinned.length; i++) {
                if (pins.itemAt(i) === plate && pin !== i) {
                    mark.gliding = true;
                    pin = i;
                }
            }
            if (plate)
                return;
        }
        const slot = body.childAt(p.x - body.x, p.y - body.y);
        if (slot?.row && slot.index !== undefined && p.y - body.y >= slot.y + slot.row.y && (pin >= 0 || slot.index !== current))
            select(slot.index);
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
    function open(result: var): void {
        if (!result?.run || result.hold)
            return;
        remember(result.key);
        done();
        result.run();
    }
    function openNumber(n: int): void {
        if (pinning && n <= offset)
            open(Search.appResult(Apps.pinned[n - 1]));
        else if (n - offset <= results.length)
            use(n - offset - 1);
    }
    // a click or a number: opens it, or selects what is not opened with one press
    function use(i: int): void {
        pick(i);
        if (!results[i].dial)
            open(results[i]);
    }

    // the answer goes to the clipboard, and with paste to the window too
    function answer(paste: bool): void {
        if (!sheet.ready)
            return;
        const text = sheet.bare;
        Sums.keep(words, sheet.result.value);
        done();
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
    implicitHeight: column.implicitHeight
    onQueryChanged: { picked = ""; pin = -1; back = -1; }
    onPinningChanged: if (!pinning) pin = -1
    onResultsChanged: mark.gliding = false

    Binding {
        target: Files
        property: "query"
        value: root.sign === "/" || root.sign === "" && !Options.out.includes("files") ? root.words : ""
    }
    Timer {
        running: true
        interval: Motion.morph + Motion.ms(Spec.stagger) * Spec.numbered + Motion.fade
        onTriggered: root.arriving = false
    }

    Item {
        id: column
        width: parent.width
        implicitHeight: field.height + Kit.Spec.line + list.height + Kit.Spec.line + footer.height

        Item {
            id: field
            y: root.low ? list.height + Kit.Spec.line : 0
            width: parent.width
            height: Kit.Spec.paletteField

            Icon {
                id: glass
                x: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                color: Livery.textTertiary
            }
            QueryInput {
                id: input
                anchors.left: glass.right
                anchors.right: tail.left
                anchors.margins: Livery.spaceControls
                anchors.verticalCenter: parent.verticalCenter
                placeholder: "Apps, files, settings, actions"
                served: Shared.handing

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

                    if (event.key === Qt.Key_Control) {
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
                        root.row().press();
                    } else if (enter && ctrl) {
                        if (root.result?.other?.())
                            root.done();
                        else
                            root.open(root.result);
                    } else if (enter) {
                        root.open(root.result);
                    } else if (ctrl && event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
                        root.openNumber(event.key - Qt.Key_0);
                    } else if (!ctrl && root.pin >= 0 && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
                        root.pickPin(root.pin + (event.key === Qt.Key_Right ? 1 : -1));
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
                    text: root.summing ? ")".repeat(sheet.result.ghosts) : ""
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
            Row {
                id: tail
                anchors.right: parent.right
                anchors.rightMargin: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter

                Loading {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Files.looking
                }
            }
        }
        Rectangle {
            y: root.low ? list.height : field.height
            width: parent.width
            height: Kit.Spec.line
            color: Livery.lineSubtle
            visible: !root.low || list.height > 0
        }

        ScrollArea {
            id: list
            y: root.low ? 0 : field.height + Kit.Spec.line
            width: parent.width
            height: Math.min(contentHeight, 2 * Kit.Spec.menuPadding + 2 * Kit.Spec.paletteLabel
                + (root.pinning ? pins.height : 0) + Kit.Spec.menuVisible * (Kit.Spec.paletteRow + Kit.Spec.menuGap))
            // nothing pinned and nothing recent: only the field and its keys
            contentHeight: body.implicitHeight > 0 ? body.implicitHeight + 2 * Kit.Spec.menuPadding : 0
            onMovementStarted: scroll.stop()

            Glide {
                id: scroll
                target: list
                property: "contentY"
            }
            HoverHandler {
                property point last: Qt.point(-1, -1)
                target: null
                onPointChanged: {
                    const now = point.scenePosition;
                    const moved = last.x >= 0 && (now.x !== last.x || now.y !== last.y);
                    last = Qt.point(now.x, now.y);
                    if (hovered && moved)
                        root.point(list.mapFromItem(null, now.x, now.y));
                }
            }

            // under everything: the plates of the pinned apps, then the highlight
            Repeater {
                model: root.pinning ? Apps.pinned.length : 0

                Rectangle {
                    required property int index
                    x: body.x + pins.x + pins.row.x + index * (width + Spec.pinGap)
                    y: body.y + pins.y + pins.row.y
                    width: (pins.width - (Spec.pins - 1) * Spec.pinGap) / Spec.pins
                    height: Spec.pinHeight
                    radius: Spec.pinRadius
                    color: Livery.bgGroup
                }
            }
            Highlight {
                id: mark
                within: list.contentItem
                target: root.pin >= 0 ? pins.itemAt(root.pin) : root.marked
                visible: root.result !== null && !root.summing
            }

            Column {
                id: body
                x: Kit.Spec.menuPadding
                y: Kit.Spec.menuPadding
                width: list.width - 2 * x
                spacing: Kit.Spec.menuGap

                Pins {
                    id: pins
                    width: parent.width
                    visible: root.pinning
                    numbers: root.ctrl
                    focusItem: input
                    onChosen: app => root.open(Search.appResult(app))
                }
                Answer {
                    id: sheet
                    width: parent.width
                    sum: root.summing ? root.words : ""
                    visible: root.summing
                }
                Label {
                    x: Kit.Spec.menuItemPadding
                    height: Kit.Spec.paletteRow
                    color: Livery.textBody
                    text: root.sign === "/" && !Files.available ? Files.why
                        : root.sign === "@" && root.words === "" ? Niri.why || "No open windows"
                        : root.sign === "/" && root.words.length < Spec.fileLetters ? "Type the name of a file"
                        : Files.looking ? "Searching" : `No matches for “${root.words}”`
                    visible: root.nothing && !root.summing && root.query.trim() !== ""
                }
                Repeater {
                    id: rows
                    model: root.results

                    Column {
                        id: slot

                        required property int index
                        required property var modelData
                        property alias row: row
                        readonly property int number: root.offset + index + 1

                        width: body.width
                        spacing: Kit.Spec.menuGap

                        SmallLabel {
                            x: Kit.Spec.menuItemPadding
                            height: Kit.Spec.paletteLabel
                            text: slot.modelData.group
                            visible: text !== "" && text !== root.results[slot.index - 1]?.group
                        }
                        // there can be many: each is made once it is near the view. Before
                        // the slots are laid out, none can be higher than this
                        Loader {
                            id: row

                            readonly property real above: Math.max(slot.y, slot.index * (Kit.Spec.paletteRow + Kit.Spec.menuGap))
                            readonly property bool near: selected
                                || above + slot.height > list.contentY - list.height / 2 && above < list.contentY + 1.5 * list.height
                            readonly property bool selected: root.pin < 0 && slot.index === root.current

                            width: parent.width
                            height: slot.modelData.picture ? Spec.imageRow : Kit.Spec.paletteRow
                            onNearChanged: if (near) active = true
                            onSelectedChanged: if (selected) root.marked = item
                            active: false
                            Component.onCompleted: if (near) active = true

                            sourceComponent: ResultRow {
                                focusItem: input
                                result: slot.modelData
                                query: slot.modelData.picture ? root.words.replace(/^wallpapers?\s*/i, "") : root.words
                                marked: true
                                selected: row.selected
                                Component.onCompleted: if (selected) root.marked = this
                                number: root.ctrl && slot.number <= Spec.numbered ? String(slot.number) : ""
                                onClicked: root.use(slot.index)
                                onConfirmed: { root.done(); result.run(); }
                            }
                        }

                        SequentialAnimation {
                            running: true
                            PropertyAction { target: slot; property: "opacity"; value: root.arriving ? 0 : 1 }
                            PauseAnimation { duration: root.arriving ? Motion.morph + slot.index * Motion.ms(Spec.stagger) : 0 }
                            NumberAnimation { target: slot; property: "opacity"; to: 1; duration: root.arriving ? Motion.fade : 0 }
                        }
                    }
                }
            }
        }

        Rectangle {
            y: footer.y - height
            width: parent.width
            height: Kit.Spec.line
            color: Livery.lineSubtle
        }
        Item {
            id: footer
            y: parent.implicitHeight - height
            width: parent.width
            height: Kit.Spec.paletteFooter

            Label {
                x: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Livery.textTertiary
                text: root.nothing ? "No results" : root.results.length === 1 ? "1 result" : `${root.results.length} results`
                visible: root.query.trim() !== "" && !root.summing
            }
            // the prefixes; only their keys when the way to a window needs the room
            Row {
                id: prefixes
                x: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                spacing: Kit.Spec.paletteFooterGap
                visible: root.query.trim() === ""

                Repeater {
                    model: [{ key: "=", text: "Calculate" }, { key: ">", text: "Actions" }, { key: "/", text: "Files" }, { key: "@", text: "Windows" }].filter(p => Search.prefixes.includes(p.key))

                    KeyHint {
                        required property var modelData
                        keys: [modelData.key]
                        text: root.result?.live ? "" : modelData.text
                    }
                }
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                spacing: Kit.Spec.paletteFooterGap

                KeyHint { keys: ["↑", "↓"]; text: "Move"; visible: root.results.length > 1 && !prefixes.visible }
                KeyHint { keys: ["Tab"]; text: "Group"; visible: root.grouped }
                KeyHint { keys: ["←", "→"]; text: "Adjust"; visible: (root.result?.dial ?? null) !== null }
                KeyHint { keys: ["Ctrl", "↵"]; text: "Go to its window"; visible: root.result?.live ?? false }
                KeyHint { keys: ["↵"]; text: root.result?.hold ? "Hold" : "Open"; visible: (root.result?.run ?? null) !== null }
                KeyHint { keys: ["↑"]; text: "Earlier"; visible: root.summing && Sums.past.length > 0 }
                KeyHint { keys: ["↵"]; text: "Copy"; visible: root.summing && sheet.ready }
                KeyHint { keys: ["Shift", "↵"]; text: "Paste"; visible: root.summing && sheet.ready }
                KeyHint { keys: ["Esc"]; text: "Close" }
            }
        }
    }
}
