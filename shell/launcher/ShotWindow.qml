import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.kit
import qs.kit as Kit
import qs.launcher
import qs.pills as Pills

// One screen while a picture is being taken: a still of it, the frame, the tools.
PanelWindow {
    id: root

    required property var shot // Screenshot.qml
    readonly property bool here: shot.output === screen?.name
    readonly property bool picking: shot.stage === "picking"
    readonly property real scale: view.implicitWidth > 0 ? view.implicitWidth / width : 1 // px per unit
    // clear of the shelf, which is as large as the screen makes it
    readonly property real edge: !Shared.docks[screen?.name] ? Spec.shotEdge
        : ((Pills.Options.hangs(screen.name) ? 0 : Spec.dockEdge) + Spec.dockHeight) * Math.min(width, height) / Spec.design + Spec.shotAir
    readonly property rect region: shot.mode === "screen" ? Qt.rect(0, 0, width, height) : shot.region

    function crop(done: var): void {
        const size = Qt.size(Math.round(region.width * scale), Math.round(region.height * scale));
        cut.sourceRect = region;
        cut.textureSize = size;
        if (!cut.grabToImage(result => done(result), size))
            done(null);
    }
    // whole pixels, inside the screen
    function fitted(r: rect): rect {
        const snap = v => Math.round(v * scale) / scale;
        const w = Math.min(width, Math.max(Spec.shotLeast, r.width)), h = Math.min(height, Math.max(Spec.shotLeast, r.height));
        return Qt.rect(snap(Math.max(0, Math.min(width - w, r.x))), snap(Math.max(0, Math.min(height - h, r.y))), snap(w), snap(h));
    }

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "pole-screenshot"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: picking && here ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    // while it waits, the desktop is yours
    mask: Region { item: root.picking ? all : root.shot.stage === "waiting" && root.here ? count : null }

    Item { id: all; anchors.fill: parent }

    Image {
        id: view
        anchors.fill: parent
        cache: false
        source: root.shot.sees ? root.shot.stillOf(root.screen?.name ?? "") : ""
        visible: root.picking
    }
    ShaderEffectSource {
        id: cut
        width: root.region.width
        height: root.region.height
        sourceItem: view
        live: false
        visible: false
    }

    FocusScope {
        id: desk
        anchors.fill: parent
        focus: true
        visible: root.picking

        Keys.onPressed: event => {
            Modality.keys = true;
            event.accepted = true;
            if (event.key === Qt.Key_Escape)
                root.shot.close();
            else if (event.key === Qt.Key_C && event.modifiers & Qt.ControlModifier)
                root.shot.start("copy");
            else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && !event.isAutoRepeat)
                root.shot.start("save");
            // from the tools too, where ← and → are theirs
            else if ((event.key === Qt.Key_Up || event.key === Qt.Key_Down) && root.shot.mode === "window")
                root.shot.step(event.key === Qt.Key_Up ? -1 : 1);
            else
                event.accepted = false;
        }

        // around the frame, or everywhere
        Item {
            id: hole
            readonly property bool open: root.here && root.shot.mode !== "window"
            x: open ? root.region.x : 0
            y: open ? root.region.y : 0
            width: open ? root.region.width : 0
            height: open ? root.region.height : 0
        }
        Repeater {
            model: [
                Qt.rect(0, 0, desk.width, hole.y),
                Qt.rect(0, hole.y, hole.x, hole.height),
                Qt.rect(hole.x + hole.width, hole.y, desk.width - hole.x - hole.width, hole.height),
                Qt.rect(0, hole.y + hole.height, desk.width, desk.height - hole.y - hole.height)
            ]

            Rectangle {
                required property rect modelData
                x: modelData.x
                y: modelData.y
                width: modelData.width
                height: modelData.height
                color: Dark.bgFloat
                opacity: Spec.shotDims
            }
        }

        MouseArea {
            id: hand

            property string part // new, move, or a corner: "tl", "tr", "bl", "br"
            property point from
            property rect before
            readonly property bool regional: root.shot.mode === "region"

            function under(x: real, y: real): string {
                const r = root.region, near = (a, b) => Math.abs(a - b) <= Spec.shotReach;
                if (!root.here)
                    return "new";
                const v = near(y, r.y) ? "t" : near(y, r.y + r.height) ? "b" : "";
                const h = near(x, r.x) ? "l" : near(x, r.x + r.width) ? "r" : "";
                if (v && h)
                    return v + h;
                return x > r.x && x < r.x + r.width && y > r.y && y < r.y + r.height ? "move" : "new";
            }

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: {
                if (!regional)
                    return Qt.ArrowCursor;
                const at = pressed ? part : under(mouseX, mouseY);
                return at === "move" ? Qt.SizeAllCursor : at === "tl" || at === "br" ? Qt.SizeFDiagCursor
                    : at === "tr" || at === "bl" ? Qt.SizeBDiagCursor : Qt.CrossCursor;
            }
            // the screen under the pointer is the one meant
            onPositionChanged: mouse => {
                if (!regional && root.shot.mode === "screen")
                    root.shot.output = root.screen.name;
                if (!pressed || !regional)
                    return;
                const dx = mouse.x - from.x, dy = mouse.y - from.y;
                if (part === "new" && Math.max(Math.abs(dx), Math.abs(dy)) < Spec.shotLeast)
                    return;
                if (part === "move") {
                    root.shot.region = root.fitted(Qt.rect(before.x + dx, before.y + dy, before.width, before.height));
                    return;
                }
                // the corner that stays
                const x = part === "new" ? from.x : part[1] === "l" ? before.x + before.width : before.x;
                const y = part === "new" ? from.y : part[0] === "t" ? before.y + before.height : before.y;
                const toX = Math.max(0, Math.min(width, mouse.x)), toY = Math.max(0, Math.min(height, mouse.y));
                root.shot.output = root.screen.name;
                root.shot.region = root.fitted(Qt.rect(Math.min(x, toX), Math.min(y, toY), Math.abs(toX - x), Math.abs(toY - y)));
            }
            onPressed: mouse => {
                frame.forceActiveFocus();
                Modality.keys = false;
                from = Qt.point(mouse.x, mouse.y);
                before = root.region;
                part = under(mouse.x, mouse.y);
            }
        }

        Item {
            id: frame
            x: hole.x
            y: hole.y
            width: hole.width
            height: hole.height
            focus: true
            activeFocusOnTab: true
            Accessible.role: Accessible.Graphic
            Accessible.name: size.text

            // arrows move it, or with ctrl its far corner; shift goes pixel by pixel
            Keys.onPressed: event => {
                const x = (event.key === Qt.Key_Right) - (event.key === Qt.Key_Left);
                const y = (event.key === Qt.Key_Down) - (event.key === Qt.Key_Up);
                event.accepted = x !== 0 || y !== 0;
                if (!event.accepted)
                    return;
                const mode = root.shot.mode, r = root.shot.region;
                if (mode === "window") {
                    root.shot.step(x + y);
                } else if (mode === "screen") {
                    root.shot.nextScreen(x + y);
                } else {
                    const by = event.modifiers & Qt.ShiftModifier ? 1 / root.scale : Spec.shotStep;
                    root.shot.region = root.fitted(event.modifiers & Qt.ControlModifier
                        ? Qt.rect(r.x, r.y, Math.min(root.width - r.x, r.width + x * by), Math.min(root.height - r.y, r.height + y * by))
                        : Qt.rect(r.x + x * by, r.y + y * by, r.width, r.height));
                }
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: root.shot.mode === "region" ? -Kit.Spec.line : 0
                color: "transparent"
                border.width: Kit.Spec.line
                border.color: Dark.textPrimary
                visible: hole.open
            }
            Repeater {
                model: hole.open && root.shot.mode === "region" ? 4 : 0

                Point {
                    required property int index
                    x: (index % 2) * frame.width - width / 2
                    y: Math.floor(index / 2) * frame.height - height / 2
                    implicitWidth: Spec.shotPoint
                    implicitHeight: Spec.shotPoint
                    flag: Dark.textPrimary
                }
            }
            Label {
                id: size
                readonly property bool outside: frame.y >= Spec.shotSize
                x: outside ? 0 : Livery.spaceControls
                y: outside ? -Spec.shotSize + (Spec.shotSize - height) / 2 : Livery.spaceControls
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Dark.textPrimary
                text: `${Math.round(root.region.width * root.scale)} × ${Math.round(root.region.height * root.scale)}`
                visible: hole.open
            }
        }

        // no window can be pointed at: niri does not say where they are
        TileSurface {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: tools.top
            anchors.bottomMargin: Livery.spaceControls
            width: Spec.shotList
            height: Math.min(names.contentHeight, 2 * Kit.Spec.menuPadding + Kit.Spec.menuVisible * (Kit.Spec.paletteRow + Kit.Spec.menuGap))
            radius: Spec.radius
            visible: root.here && root.shot.mode === "window"

            ScrollArea {
                id: names
                anchors.fill: parent
                contentHeight: rows.implicitHeight + 2 * Kit.Spec.menuPadding

                Column {
                    id: rows
                    x: Kit.Spec.menuPadding
                    y: Kit.Spec.menuPadding
                    width: names.width - 2 * x
                    spacing: Kit.Spec.menuGap

                    Label {
                        x: Kit.Spec.menuItemPadding
                        height: Kit.Spec.paletteRow
                        color: Livery.textBody
                        text: root.shot.whyNoWindows
                        visible: text !== ""
                    }
                    Repeater {
                        model: root.shot.listed

                        ResultRow {
                            required property int index
                            required property var modelData
                            width: rows.width
                            radius: Spec.radius - Kit.Spec.menuPadding
                            focusItem: frame
                            onTile: true
                            marks: true
                            result: modelData
                            selected: index === root.shot.window
                            onSelectedChanged: if (selected) index === 0 ? names.contentY = 0 : names.show(this) // the first with the room above it
                            onClicked: root.shot.window = index
                        }
                    }
                }
            }
        }

        TileSurface {
            id: tools
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.edge
            width: row.implicitWidth + 2 * Spec.shotPadding
            height: Spec.shotTools
            radius: height / 2
            visible: root.here

            MouseArea { anchors.fill: parent } // clicks on it stay on it
            Row {
                id: row
                x: Spec.shotPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: Spec.shotPadding

                Segmented {
                    anchors.verticalCenter: parent.verticalCenter
                    model: ["Photo", "Video"]
                    current: root.shot.video ? 1 : 0
                    onChosen: i => root.shot.video = i === 1
                    onPicked: root.shot.start("save")
                }
                Segmented {
                    anchors.verticalCenter: parent.verticalCenter
                    model: ["Region", "Window", "Screen"] // shot.modes
                    current: root.shot.modes.indexOf(root.shot.mode)
                    onChosen: i => root.shot.mode = root.shot.modes[i]
                    onPicked: root.shot.start("save")
                }
                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "ghost"
                    text: `Delay ${root.shot.delay} s`
                    onClicked: root.shot.nextDelay()
                }
                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "ghost"
                    text: root.shot.sound ? "Sound on" : "Sound off"
                    visible: root.shot.video
                    onClicked: root.shot.sound = !root.shot.sound
                }
                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "ghost"
                    text: root.shot.microphone ? "Microphone on" : "Microphone off"
                    visible: root.shot.video
                    onClicked: root.shot.microphone = !root.shot.microphone
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    color: Livery.textTertiary
                    text: "Asks for your password"
                    visible: root.shot.video && root.shot.recorder.asks && root.shot.mode !== "window" && root.shot.problem === ""
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    color: Livery.signalCaution
                    text: root.shot.video && !root.shot.recorder.found ? "It needs gpu-screen-recorder"
                        : root.shot.video || root.shot.mode === "window" ? root.shot.problem : root.shot.blind || root.shot.problem
                    visible: text !== ""
                }
                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Copy"
                    tip: "Copy"
                    tipKey: "Ctrl C"
                    enabled: root.shot.ready
                    visible: !root.shot.video
                    onClicked: root.shot.start("copy")
                }
                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    kind: "primary"
                    text: !root.shot.video ? "Save" : root.shot.recorder.on ? "Stop" : "Record"
                    key: "↵"
                    enabled: root.shot.ready
                    onClicked: root.shot.start("save")
                }
            }
        }
    }

    // the wait, gone before the picture is taken
    TileSurface {
        id: count
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.edge
        width: wait.implicitWidth + 2 * Spec.shotPadding
        height: Spec.shotTools
        radius: height / 2
        visible: root.here && root.shot.stage === "waiting" && root.shot.left > 0

        Row {
            id: wait
            x: Spec.shotPadding
            anchors.verticalCenter: parent.verticalCenter
            spacing: Spec.shotPadding

            Label {
                anchors.verticalCenter: parent.verticalCenter
                width: Livery.sizeHeightTouch
                horizontalAlignment: Text.AlignHCenter
                type: Livery.typeLabelPointer
                font.letterSpacing: 0
                color: Livery.textPrimary
                text: `${root.shot.left} s`
            }
            Button {
                anchors.verticalCenter: parent.verticalCenter
                text: "Cancel"
                onClicked: root.shot.close()
            }
        }
    }
}
