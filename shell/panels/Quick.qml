import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.services
import qs.panels

// Quick settings: the switches you keep, the power profile, brightness and
// volume, and what is playing. Wi-fi and bluetooth are pages inside it. The
// tiles are arranged right here.
Panel {
    id: root

    property real most: 0 // the height there is
    property bool editing: false
    readonly property string page: open ? Shared.page : kept
    property string kept // the page stays while the panel slides out
    property string dragged: ""

    // what each tile says and does
    readonly property var facts: ({
        "network": {
            name: Network.hasWifi ? "Wi-Fi" : "Network",
            text: !Network.available ? "Not running" : Network.hasWifi && !Network.wifiOn && !Network.wired ? "Off"
                : Network.connected && Privacy.hides("networks") ? "Connected" : Network.name || "Not connected",
            lit: Network.wifiOn, able: Network.available, ok: !Network.hasWifi && Network.connected,
            acts: Network.hasWifi, page: Network.hasWifi ? "wi-fi" : "",
            act: () => Network.setWifi(!Network.wifiOn)
        },
        "bluetooth": {
            name: "Bluetooth",
            text: !Bluetooth.available ? (Bluetooth.bluez ? "No adapter" : "Not running") : Bluetooth.blocked ? "Blocked"
                : !Bluetooth.on ? "Off" : Bluetooth.mine.filter(d => d.connected).map(d => d.name).join(", ") || "On",
            lit: Bluetooth.on, able: Bluetooth.available, acts: !Bluetooth.blocked,
            page: Bluetooth.available ? "bluetooth" : "",
            act: () => Bluetooth.set(!Bluetooth.on)
        },
        "microphone": {
            name: "Microphone",
            text: !Audio.hasSource ? "None" : Audio.sourceMuted ? "Muted" : "On",
            lit: Audio.hasSource && Audio.sourceMuted, able: Audio.hasSource, acts: true, page: "",
            act: () => Audio.muteSource(!Audio.sourceMuted)
        },
        "record": {
            name: "Record",
            text: Shared.recording > 0 ? "Stop recording" : "Screen or area",
            lit: Shared.recording > 0, able: (Shared.offered.record ?? false) || Shared.recording > 0, acts: true, page: "",
            act: () => Shared.recording > 0 ? Shared.stopRecording() : Shared.show("record", "")
        },
        "screenshot": {
            name: "Screenshot", text: "Area, window or screen",
            lit: false, able: Shared.offered.screenshot ?? false, acts: true, page: "",
            act: () => Shared.show("screenshot", "")
        },
        "light theme": {
            name: "Light theme", text: Livery.theme === "light" ? "On" : "Off",
            lit: Livery.theme === "light", able: true, acts: true, page: "",
            act: from => {
                Shared.themeFrom = from;
                Config.set("theme", Livery.theme === "light" ? "dark" : "light");
            }
        },
        "colour picker": {
            name: "Colour picker", text: "Copies a colour",
            lit: false, able: Niri.available, acts: true, page: "",
            act: () => {
                Shared.hide("quick settings");
                Pick.start();
            }
        }
    })

    function go(page: string): void {
        Shared.page = page;
        if (page === "")
            tiles.forceActiveFocus();
    }
    function edit(on: bool): void {
        if (!on && dragged !== "")
            drop();
        editing = on;
        tiles.forceActiveFocus();
    }
    function drop(): void {
        dragged = "";
        Tiles.save();
    }

    edge: Qt.RightEdge
    width: Spec.width
    height: Math.min(most, body.height + 2 * Livery.spacePanel)
    onPageChanged: if (open) kept = page
    onOpenChanged: {
        if (open) {
            kept = page;
            uptime.reload();
            if (page === "")
                tiles.forceActiveFocus();
        } else
            editing = false;
    }
    Keys.onEscapePressed: {
        if (editing)
            edit(false);
        else if (page !== "")
            go("");
        else
            Shared.hide("quick settings");
    }

    Behavior on height {
        enabled: root.shown === 1
        Morph {}
    }

    MouseArea { anchors.fill: parent } // clicks on it stay on it

    FileView {
        id: uptime
        path: "/proc/uptime"
        blockLoading: true
        printErrors: false
    }
    SystemClock {
        precision: SystemClock.Minutes
        enabled: root.open
        onDateChanged: uptime.reload()
    }

    Item {
        id: view
        anchors.fill: parent
        clip: true // while the height moves

        ScrollArea { // a very short screen
            anchors.fill: parent
            contentHeight: body.height + 2 * Livery.spacePanel
            clip: interactive

            Item {
                id: body
                x: Livery.spacePanel
                y: Livery.spacePanel
                width: root.width - 2 * x
                height: root.page === "" ? main.height : pages.height

                Loader {
                    id: pages
                    width: parent.width
                    active: root.page !== ""
                    sourceComponent: root.page === "wi-fi" ? wifi : root.page === "bluetooth" ? bluetooth : null
                }
                Component {
                    id: wifi
                    WifiPage { onBack: root.go("") }
                }
                Component {
                    id: bluetooth
                    BluetoothPage { onBack: root.go("") }
                }

                Column {
                    id: main
                    width: parent.width
                    spacing: Livery.spaceControls
                    visible: root.page === ""

                    Item {
                        width: parent.width
                        height: Kit.Spec.avatarSizes[1]

                        Avatar {
                            id: avatar
                            initials: (Quickshell.env("USER") ?? "").slice(0, 2)
                            visible: !root.editing
                        }
                        Column {
                            x: avatar.width + Kit.Spec.fieldGap
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !root.editing

                            Label {
                                type: Livery.typeTitlePointer
                                text: "Your space"
                            }
                            Label {
                                type: Livery.typeLabelPointer
                                font.letterSpacing: 0
                                color: root.look.textTertiary
                                text: {
                                    const minutes = Math.floor(parseFloat(uptime.text()) / 60) || 0;
                                    const d = Math.floor(minutes / 1440), h = Math.floor(minutes / 60) % 24;
                                    const up = [d ? `${d} d` : "", h ? `${h} h` : "", d ? "" : `${minutes % 60} min`].filter(t => t).join(" ");
                                    return `Up ${up}` + (Power.available ? ` · ${Power.percent}%` : "");
                                }
                            }
                        }
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            type: Livery.typeTitlePointer
                            text: "Edit tiles"
                            visible: root.editing
                        }
                        Row {
                            anchors.right: parent.right
                            spacing: Kit.Spec.fieldLabelGap
                            visible: !root.editing

                            Button {
                                kind: "ghost"
                                text: "Edit"
                                onClicked: root.edit(true)
                            }
                            Button {
                                icon: "settings"
                                tip: "Settings"
                                enabled: Shared.offered.settings ?? false
                                onClicked: Shared.show("settings", "")
                            }
                            Button {
                                icon: "power"
                                tip: "Power"
                                onClicked: Shared.show("power", "")
                            }
                        }
                        Row {
                            anchors.right: parent.right
                            spacing: Kit.Spec.fieldLabelGap
                            visible: root.editing

                            Button {
                                text: "Reset"
                                onClicked: Tiles.reset()
                            }
                            Button {
                                kind: "primary"
                                text: "Done"
                                onClicked: root.edit(false)
                            }
                        }
                    }

                    // One tab stop. Arrows move by where the tiles are, space
                    // switches, enter opens a page. While editing, shift and an
                    // arrow moves the tile, space changes its width, del removes it.
                    Roving {
                        id: tiles

                        readonly property real gap: Livery.spaceIconLabel
                        readonly property real half: (width - gap) / 2
                        // where each tile goes: a wide one starts a row
                        readonly property var places: {
                            const out = {};
                            let row = 0, right = false;
                            for (const tile of Tiles.list) {
                                if (tile.wide && right) {
                                    row++;
                                    right = false;
                                }
                                out[tile.id] = { x: right ? half + gap : 0, y: row * (Spec.tile + gap),
                                    width: tile.wide ? width : half };
                                if (tile.wide || right)
                                    row++;
                                right = !tile.wide && !right;
                            }
                            out.rows = row + (right ? 1 : 0);
                            return out;
                        }

                        function near(from: int, down: bool): int {
                            const here = places[Tiles.ids[from]], by = (down ? 1 : -1) * (Spec.tile + gap);
                            for (let y = here.y + by; y >= 0 && y < height; y += by) {
                                const row = Tiles.ids.filter(id => places[id].y === y && usable(Tiles.ids.indexOf(id)));
                                if (row.length > 0)
                                    return Tiles.ids.indexOf(row.find(id => places[id].x === here.x) ?? row[0]);
                            }
                            return -1;
                        }
                        function use(i: int, page: bool): void {
                            const fact = root.facts[Tiles.ids[i]];
                            if (root.editing)
                                Tiles.widen(Tiles.ids[i]);
                            else if (page && fact.page)
                                root.go(fact.page);
                            else if (fact.able && fact.acts)
                                fact.act(cells.itemAt([...Tiles.ids].sort().indexOf(Tiles.ids[i])));
                        }

                        width: parent.width
                        height: Math.max(0, places.rows * (Spec.tile + gap) - gap)
                        visible: Tiles.list.length > 0
                        count: Tiles.list.length
                        wraps: false
                        ticks: true
                        usable: i => root.editing || root.facts[Tiles.ids[i]].able
                        onCountChanged: index = Math.max(0, Math.min(index, count - 1))
                        onTicked: i => use(i, false)
                        onPicked: i => use(i, true)
                        claim: key => {
                            if (key === Qt.Key_Up || key === Qt.Key_Down) {
                                const to = near(index, key === Qt.Key_Down);
                                if (to >= 0)
                                    index = to;
                                return to >= 0;
                            }
                            if (root.editing && (key === Qt.Key_Delete || key === Qt.Key_Backspace)) {
                                Tiles.remove(Tiles.ids[index]);
                                return true;
                            }
                            return false;
                        }
                        Keys.forwardTo: [carry]

                        Item {
                            id: carry
                            Keys.onPressed: event => {
                                if (!root.editing || !(event.modifiers & Qt.ShiftModifier))
                                    return;
                                const to = event.key === Qt.Key_Left ? tiles.index - 1 : event.key === Qt.Key_Right ? tiles.index + 1
                                    : event.key === Qt.Key_Up || event.key === Qt.Key_Down ? tiles.near(tiles.index, event.key === Qt.Key_Down) : -2;
                                if (to === -2)
                                    return;
                                event.accepted = true;
                                Modality.keys = true;
                                if (to < 0 || to >= tiles.count)
                                    return;
                                Tiles.move(Tiles.ids[tiles.index], to);
                                tiles.index = to;
                                Tiles.save();
                            }
                        }

                        Repeater {
                            id: cells
                            // never reordered: what moves is where each one goes
                            model: ScriptModel { values: [...Tiles.ids].sort() }

                            Tile {
                                id: tile

                                required property string modelData
                                readonly property var fact: root.facts[modelData]
                                readonly property var place: tiles.places[modelData] ?? { x: 0, y: 0, width: 0 }
                                readonly property int at: Tiles.ids.indexOf(modelData)
                                property point from // where in the tile it was taken
                                property point to

                                x: lifted ? to.x : place.x
                                y: lifted ? to.y : place.y
                                z: lifted ? 1 : 0
                                width: place.width
                                name: fact.name
                                text: fact.text
                                lit: fact.lit
                                ok: fact.ok ?? false
                                opens: fact.page !== ""
                                wide: Tiles.wide(modelData)
                                editing: root.editing
                                lifted: root.dragged === modelData
                                enabled: root.editing || fact.able
                                interactive: !root.editing && fact.acts
                                focusItem: tiles
                                focused: tiles.ringed && tiles.index === at

                                onClicked: {
                                    tiles.index = at;
                                    fact.act(tile);
                                }
                                onOpened: root.go(fact.page)
                                onWidened: Tiles.widen(modelData)
                                onRemoved: Tiles.remove(modelData)
                                onGrabbed: at => {
                                    Modality.keys = false;
                                    to = Qt.point(x, y);
                                    from = tile.mapFromItem(null, at);
                                    root.dragged = modelData;
                                }
                                onCarried: at => {
                                    if (!lifted)
                                        return;
                                    const pointer = tiles.mapFromItem(null, at);
                                    to = Qt.point(pointer.x - from.x, pointer.y - from.y);
                                    const over = Tiles.ids.findIndex(id => {
                                        const p = tiles.places[id];
                                        return pointer.x >= p.x && pointer.x < p.x + p.width && pointer.y >= p.y && pointer.y < p.y + Spec.tile;
                                    });
                                    if (over >= 0 && over !== tile.at)
                                        Tiles.move(modelData, over);
                                }
                                onDropped: if (lifted) root.drop()

                                Behavior on x { enabled: !tile.lifted && root.shown === 1; Morph {} }
                                Behavior on y { enabled: !tile.lifted && root.shown === 1; Morph {} }
                                Behavior on width { enabled: root.shown === 1; Morph {} }
                            }
                        }
                    }

                    SmallLabel {
                        text: "Add"
                        visible: root.editing && Tiles.spare.length > 0
                    }
                    Grid {
                        width: parent.width
                        columns: 2
                        spacing: tiles.gap
                        visible: root.editing && Tiles.spare.length > 0

                        Repeater {
                            model: ScriptModel { values: Tiles.spare }

                            Button {
                                required property string modelData
                                width: tiles.half
                                height: Livery.sizeHeightTouch
                                icon: "add"
                                iconSize: Kit.Spec.iconSmall
                                text: root.facts[modelData].name
                                onClicked: {
                                    tiles.forceActiveFocus(); // this button leaves
                                    Tiles.add(modelData);
                                }
                            }
                        }
                    }

                    // the profile in force is named beside its ring
                    Rectangle {
                        width: parent.width
                        height: Livery.sizeHeightTouch
                        radius: Livery.radiusControlL
                        color: root.look.bgControl
                        visible: Power.hasProfiles && !root.editing

                        Label {
                            x: Spec.tilePadding
                            anchors.verticalCenter: parent.verticalCenter
                            font.weight: Kit.Spec.partWeight
                            text: "Power"
                        }
                        Label {
                            anchors.right: rings.left
                            anchors.rightMargin: Livery.spaceControls
                            anchors.verticalCenter: parent.verticalCenter
                            type: Livery.typeCaptionPointer
                            color: root.look.textSecondary
                            text: Power.title(Power.profile)
                        }
                        Roving {
                            id: rings
                            anchors.right: parent.right
                            anchors.rightMargin: Livery.spaceControls
                            anchors.verticalCenter: parent.verticalCenter
                            width: row.width
                            height: row.height
                            count: Power.profiles.length
                            wraps: false
                            Accessible.role: Accessible.Grouping
                            Accessible.name: "Power profile"
                            onActiveFocusChanged: index = Math.max(0, Power.profiles.indexOf(Power.profile))
                            onMoved: i => Power.setProfile(Power.profiles[i])

                            Row {
                                id: row
                                spacing: Livery.spaceChip

                                Repeater {
                                    model: Power.profiles

                                    Control {
                                        id: profile
                                        required property string modelData
                                        required property int index
                                        readonly property bool chosen: modelData === Power.profile

                                        implicitWidth: Spec.profile
                                        implicitHeight: Spec.profile
                                        radius: height / 2
                                        focusItem: rings
                                        focused: rings.ringed && rings.index === index
                                        Accessible.role: Accessible.RadioButton
                                        Accessible.name: Power.title(modelData)
                                        Accessible.checked: chosen
                                        onClicked: Power.setProfile(modelData)

                                        Rectangle {
                                            anchors.fill: parent
                                            radius: profile.radius
                                            color: profile.hovered ? root.look.bgHover : "transparent"
                                        }
                                        Ring {
                                            anchors.centerIn: parent
                                            banded: profile.chosen
                                            flag: ({ "performance": root.look.signalCritical,
                                                "balanced": root.look.signalCaution })[profile.modelData] ?? root.look.textPrimary
                                        }
                                        Tooltip {
                                            text: Power.title(profile.modelData)
                                            wanted: profile.hovered
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Amount {
                        width: parent.width
                        name: "Brightness"
                        value: Backlight.percent
                        step: Backlight.step
                        enabled: !root.editing
                        visible: Backlight.available
                        onMoved: to => Backlight.set(to)
                    }
                    Amount {
                        width: parent.width
                        name: Audio.muted ? "Muted" : "Volume"
                        value: Audio.volume
                        high: Audio.muted ? 100 : Audio.loud
                        step: Audio.step
                        enabled: Audio.available && !root.editing
                        onMoved: to => Audio.setVolume(to)
                    }
                    Media {
                        width: parent.width
                        visible: Players.available && !root.editing
                    }
                }
            }
        }
    }
}
