import QtQuick
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher

// What the island shows while it is the launcher.
FocusScope {
    id: root

    property alias query: input.text
    property alias cursor: input.cursorPosition
    property string picked // the selected result's key; "" is the first
    property bool ctrl: false
    property bool arriving: true // the rows come in after the island has its size

    readonly property string sign: Search.prefix(query)
    readonly property string words: Search.words(query)
    readonly property bool pinning: query.trim() === "" && Apps.pinned.length > 0
    readonly property var results: Search.results(query)
    readonly property int current: Math.max(0, results.findIndex(r => r.key === picked))
    readonly property var result: results[current] ?? null
    readonly property int offset: pinning ? Apps.pinned.length : 0
    readonly property bool nothing: results.length === 0 || results[0].key === "web"

    readonly property bool grouped: results.some(r => r.group !== results[0].group)

    signal done // something was opened: close, and start clean next time

    function pick(i: int): void {
        picked = results[i].key;
        list.show(rows.itemAt(i));
    }
    function row(): var {
        return rows.itemAt(current)?.row ?? null;
    }
    function move(by: int): void {
        if (results.length > 0)
            pick((current + by + results.length) % results.length);
    }
    // to the first row of the next group, or of the one before
    function jump(by: int): void {
        const firsts = results.map((r, i) => i).filter(i => i === 0 || results[i].group !== results[i - 1].group);
        if (firsts.length === 0)
            return;
        const at = firsts.filter(i => i <= current).length - 1;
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

    focus: true
    implicitHeight: column.implicitHeight
    onQueryChanged: picked = ""

    Binding {
        target: Files
        property: "query"
        value: root.sign === "" || root.sign === "/" ? root.words : ""
    }
    Timer {
        running: true
        interval: Motion.morph + Motion.ms(Spec.stagger) * Spec.numbered + Motion.fade
        onTriggered: root.arriving = false
    }

    Column {
        id: column
        width: parent.width

        Item {
            width: parent.width
            height: Kit.Spec.paletteField

            Icon {
                id: glass
                x: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                color: Livery.textTertiary
            }
            Label {
                anchors.left: input.left
                anchors.verticalCenter: parent.verticalCenter
                font.pixelSize: Kit.Spec.paletteText
                color: Livery.textTertiary
                text: "apps, files, settings, actions"
                visible: input.text === ""
            }
            TextInput {
                id: input
                anchors.left: glass.right
                anchors.right: tail.left
                anchors.margins: Livery.spaceControls
                anchors.verticalCenter: parent.verticalCenter
                focus: true
                clip: true
                selectByMouse: true
                color: Livery.textPrimary
                font.family: Livery.typeBodyPointer.family
                font.pixelSize: Kit.Spec.paletteText
                selectionColor: Livery.lineDefault
                selectedTextColor: Livery.textPrimary
                cursorDelegate: Caret {}
                Accessible.name: "apps, files, settings, actions"

                Keys.onPressed: event => {
                    Modality.keys = true;
                    const ctrl = event.modifiers & Qt.ControlModifier;
                    const shift = event.modifiers & Qt.ShiftModifier;
                    const enter = event.key === Qt.Key_Return || event.key === Qt.Key_Enter;
                    event.accepted = true;

                    if (event.key === Qt.Key_Control) {
                        root.ctrl = true;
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
            width: parent.width
            height: Kit.Spec.line
            color: Livery.lineSubtle
        }

        ScrollArea {
            id: list
            width: parent.width
            height: Math.min(contentHeight, 2 * Kit.Spec.menuPadding + 2 * Kit.Spec.paletteLabel
                + (root.pinning ? pins.height : 0) + Kit.Spec.menuVisible * (Kit.Spec.paletteRow + Kit.Spec.menuGap))
            contentHeight: body.implicitHeight + 2 * Kit.Spec.menuPadding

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
                Label {
                    x: Kit.Spec.menuItemPadding
                    height: Kit.Spec.paletteRow
                    color: Livery.textBody
                    text: root.sign === "/" && !Files.available ? Files.why
                        : root.sign === "@" && root.words === "" ? "no open windows"
                        : root.sign === "/" && root.words.length < Spec.fileLetters ? "type the name of a file"
                        : Files.looking ? "searching" : `no matches for “${root.words}”`
                    visible: root.nothing && root.query.trim() !== ""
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
                        ResultRow {
                            id: row
                            width: parent.width
                            focusItem: input
                            result: slot.modelData
                            query: root.words
                            selected: slot.index === root.current
                            number: root.ctrl && slot.number <= Spec.numbered ? String(slot.number) : ""
                            onClicked: root.use(slot.index)
                            onConfirmed: { root.done(); result.run(); }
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
            width: parent.width
            height: Kit.Spec.line
            color: Livery.lineSubtle
        }
        Item {
            width: parent.width
            height: Kit.Spec.paletteFooter

            Label {
                x: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Livery.textTertiary
                text: root.nothing ? "no results" : root.results.length === 1 ? "1 result" : `${root.results.length} results`
                visible: root.query.trim() !== ""
            }
            Row {
                x: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                spacing: Kit.Spec.paletteFooterGap
                visible: root.query.trim() === ""

                Repeater {
                    model: [{ key: ">", text: "actions" }, { key: "/", text: "files" }, { key: "@", text: "windows" }]

                    KeyHint {
                        required property var modelData
                        keys: [modelData.key]
                        text: modelData.text
                    }
                }
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Livery.spacePanel
                anchors.verticalCenter: parent.verticalCenter
                spacing: Kit.Spec.paletteFooterGap

                KeyHint { keys: ["↑", "↓"]; text: "move"; visible: root.results.length > 1 }
                KeyHint { keys: ["tab"]; text: "group"; visible: root.grouped }
                KeyHint { keys: ["←", "→"]; text: "adjust"; visible: (root.result?.dial ?? null) !== null }
                KeyHint { keys: ["ctrl", "↵"]; text: "go to its window"; visible: root.result?.live ?? false }
                KeyHint { keys: ["↵"]; text: root.result?.hold ? "hold" : "open"; visible: (root.result?.run ?? null) !== null }
                KeyHint { keys: ["esc"]; text: "close" }
            }
        }
    }
}
