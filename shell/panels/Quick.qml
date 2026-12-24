import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.kit
import qs.kit as Kit
import qs.config
import qs.services
import qs.panels

// Quick settings, a column of tiles: who you are, the switches you keep, the power
// profile, brightness and volume, and what is playing. Wi-fi and bluetooth take the place
// of all but the first. The switches are arranged right here.
Sheet {
    id: root

    property real most: 0 // the height there is
    property bool editing: false
    readonly property real goal: Math.min(most, body.height)
    readonly property string page: open ? Shared.page : kept
    property string kept // the page stays while the panel slides out
    property string dragged: ""

    // what each tile says and does
    readonly property var facts: ({
        "network": {
            icon: Network.hasWifi ? "wifi" : "web",
            name: Network.hasWifi ? "Wi-Fi" : "Wired",
            text: !Network.available ? "Not running" : Network.hasWifi && !Network.wifiOn && !Network.wired ? "Off"
                : Network.connected && (!Network.hasWifi || Privacy.hides("networks")) ? "Connected" : Network.name || "Not connected",
            lit: Network.wifiOn || !Network.hasWifi && Network.connected, able: Network.available,
            acts: Network.hasWifi, page: Network.hasWifi ? "wi-fi" : "",
            act: () => Network.setWifi(!Network.wifiOn)
        },
        "bluetooth": {
            icon: "bluetooth",
            name: "Bluetooth",
            text: !Bluetooth.available ? (Bluetooth.bluez ? "No adapter" : "Not running") : Bluetooth.blocked ? "Blocked"
                : !Bluetooth.on ? "Off" : Bluetooth.mine.filter(d => d.connected).map(d => d.name).join(", ") || "On",
            lit: Bluetooth.on, able: Bluetooth.available, acts: !Bluetooth.blocked,
            page: Bluetooth.available ? "bluetooth" : "",
            act: () => Bluetooth.set(!Bluetooth.on)
        },
        "microphone": {
            icon: "microphone",
            name: "Microphone",
            text: !Audio.hasSource ? "None" : Audio.sourceMuted ? "Muted" : "On",
            lit: Audio.hasSource && Audio.sourceMuted, able: Audio.hasSource, acts: true, page: "",
            act: () => Audio.muteSource(!Audio.sourceMuted)
        },
        "record": {
            icon: "camera",
            name: "Record",
            text: Shared.recording > 0 ? "Stop recording" : "Screen or area",
            lit: Shared.recording > 0, able: (Shared.offered.record ?? false) || Shared.recording > 0, acts: true, page: "",
            act: () => Shared.recording > 0 ? Shared.stopRecording() : Shared.show("record", "")
        },
        "screenshot": {
            icon: "screenshot", name: "Screenshot", text: "Area or window",
            lit: false, able: Shared.offered.screenshot ?? false, acts: true, page: "",
            act: () => Shared.show("screenshot", "")
        },
        "light theme": {
            icon: "appearance", name: "Light theme", text: Livery.theme === "light" ? "On" : "Off",
            lit: Livery.theme === "light", able: true, acts: true, page: "",
            act: from => {
                Shared.themeFrom = from;
                Config.set("theme", Livery.theme === "light" ? "dark" : "light");
            }
        },
        "colour picker": {
            icon: "dropper", name: "Colour picker", text: "Copy a colour",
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

    width: Spec.width
    height: goal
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

    FileView {
        id: host
        path: "/proc/sys/kernel/hostname"
        blockLoading: true
        printErrors: false
    }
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

    // larger than the panel, so the shadows are not cut; under it only as far as the gap
    Item {
        id: view
        x: -Spec.margin
        y: -Spec.margin
        width: root.width + 2 * Spec.margin
        height: root.height + Spec.margin + Livery.spacePanel
        clip: root.height !== root.goal // while the height moves

        ScrollArea { // a very short screen
            x: Spec.margin
            y: Spec.margin
            width: root.width
            height: root.height
            contentHeight: body.height
            clip: root.goal === root.most

            Column {
                id: body
                width: root.width
                spacing: Spec.gap

                TileSurface {
                    width: parent.width
                    height: Spec.head

                    Avatar {
                        id: avatar
                        x: Spec.inset
                        anchors.verticalCenter: parent.verticalCenter
                        width: Spec.avatar
                        height: Spec.avatar
                        initials: (Quickshell.env("USER") ?? "").slice(0, 2)
                        visible: !root.editing
                    }
                    Column {
                        x: avatar.x + avatar.width + Kit.Spec.fieldGap
                        anchors.verticalCenter: parent.verticalCenter
                        width: buttons.x - Livery.spaceIconLabel - x
                        visible: !root.editing

                        Label {
                            width: parent.width
                            elide: Text.ElideRight
                            type: Livery.typeTitlePointer
                            text: Quickshell.env("USER") + "@" + host.text().trim()
                        }
                        Label {
                            width: parent.width
                            elide: Text.ElideRight
                            color: Livery.textSecondary
                            text: {
                                const minutes = Math.floor(parseFloat(uptime.text()) / 60) || 0;
                                const d = Math.floor(minutes / 1440), h = Math.floor(minutes / 60) % 24;
                                const up = [d ? `${d} d` : "", h ? `${h} h` : "", d ? "" : `${minutes % 60} min`].filter(t => t).join(" ");
                                return `Up ${up}` + (Power.available ? ` · ${Power.percent}%` : "");
                            }
                        }
                    }
                    Label {
                        x: Spec.inset
                        anchors.verticalCenter: parent.verticalCenter
                        type: Livery.typeTitlePointer
                        text: "Edit tiles"
                        visible: root.editing
                    }
                    Row {
                        id: buttons
                        anchors.right: parent.right
                        anchors.rightMargin: Spec.headEnd
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !root.editing

                        Button {
                            kind: "ghost"
                            text: "Edit"
                            visible: root.page === ""
                            onClicked: root.edit(true)
                        }
                        Button {
                            kind: "ghost"
                            icon: "settings"
                            tip: "Settings"
                            enabled: Shared.offered.settings ?? false
                            onClicked: Shared.show("settings", "")
                        }
                        Button {
                            kind: "ghost"
                            icon: "power"
                            tip: "Power"
                            onClicked: Shared.show("power", "")
                        }
                    }
                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: Spec.inset
                        anchors.verticalCenter: parent.verticalCenter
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

                TileSurface {
                    width: parent.width
                    height: pages.height + 2 * Livery.spacePanel
                    visible: root.page !== ""

                    Loader {
                        id: pages
                        x: Livery.spacePanel
                        y: Livery.spacePanel
                        width: parent.width - 2 * x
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
                }

                Column {
                    id: main
                    width: parent.width
                    spacing: Spec.gap
                    visible: root.page === ""

                    // One tab stop. Arrows move by where the tiles are, space
                    // switches, enter opens a page. While editing, shift and an
                    // arrow moves the tile, space changes its width, del removes it.
                    Roving {
                        id: tiles

                        readonly property real gap: Spec.gap
                        readonly property real one: (width - (Spec.columns - 1) * gap) / Spec.columns
                        // where each tile goes: a wide one takes two columns
                        readonly property var places: {
                            const out = {};
                            let row = 0, column = 0;
                            for (const tile of Tiles.list) {
                                const takes = tile.wide ? 2 : 1;
                                if (column + takes > Spec.columns) {
                                    row++;
                                    column = 0;
                                }
                                out[tile.id] = { x: column * (one + gap), y: row * (Spec.tile + gap),
                                    width: takes * one + (takes - 1) * gap };
                                column += takes;
                            }
                            out.rows = row + (column > 0 ? 1 : 0);
                            return out;
                        }

                        function near(from: int, down: bool): int {
                            const here = places[Tiles.ids[from]], by = (down ? 1 : -1) * (Spec.tile + gap);
                            for (let y = here.y + by; y >= 0 && y < height; y += by) {
                                const row = Tiles.ids.filter(id => places[id].y === y && usable(Tiles.ids.indexOf(id)));
                                const far = id => Math.abs(places[id].x - here.x);
                                if (row.length > 0)
                                    return Tiles.ids.indexOf(row.reduce((best, id) => far(id) < far(best) ? id : best));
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
                                fact.act(cells.itemAt([...Tiles.ids].sort().indexOf(Tiles.ids[i])).well);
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
                                icon: fact.icon
                                lit: fact.lit
                                acts: fact.acts
                                opens: fact.page !== ""
                                wide: Tiles.wide(modelData)
                                editing: root.editing
                                lifted: root.dragged === modelData
                                enabled: root.editing || fact.able
                                focusItem: tiles
                                focused: tiles.ringed && tiles.index === at

                                onUsed: {
                                    tiles.index = at;
                                    fact.act(well);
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

                    TileSurface {
                        width: parent.width
                        height: more.height + 2 * Livery.spacePanel
                        visible: root.editing && Tiles.spare.length > 0

                        Column {
                            id: more
                            x: Spec.inset
                            y: Livery.spacePanel
                            width: parent.width - 2 * x
                            spacing: Livery.spaceIconLabel

                            SmallLabel { text: "Add" }
                            Grid {
                                id: spare
                                width: parent.width
                                columns: 2
                                spacing: Livery.spaceIconLabel

                                Repeater {
                                    model: ScriptModel { values: Tiles.spare }

                                    Button {
                                        required property string modelData
                                        width: (spare.width - spare.spacing) / 2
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
                        }
                    }

                    // the profile in force is named beside its ring
                    TileSurface {
                        width: parent.width
                        height: Spec.power
                        visible: Power.hasProfiles && !root.editing

                        Label {
                            x: Spec.inset
                            anchors.verticalCenter: parent.verticalCenter
                            type: Livery.typeTitlePointer
                            text: "Power"
                        }
                        Label {
                            anchors.right: rings.left
                            anchors.rightMargin: Livery.spaceControls
                            anchors.verticalCenter: parent.verticalCenter
                            color: Livery.textSecondary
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
                                            color: profile.hovered ? Livery.bgHover : "transparent"
                                        }
                                        Ring {
                                            anchors.centerIn: parent
                                            banded: profile.chosen
                                            flag: ({ "performance": Livery.signalCritical,
                                                "balanced": Livery.signalCaution })[profile.modelData] ?? Livery.textPrimary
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

                    TileSurface {
                        width: parent.width
                        height: levels.height + 2 * Spec.levelPadding

                        Column {
                            id: levels
                            x: Spec.inset
                            y: Spec.levelPadding
                            width: parent.width - 2 * x

                            Amount {
                                width: parent.width
                                icon: "brightness"
                                name: "Brightness"
                                value: Backlight.percent
                                step: Backlight.step
                                enabled: !root.editing
                                visible: Backlight.available
                                onMoved: to => Backlight.set(to)
                            }
                            Amount {
                                width: parent.width
                                icon: Audio.icon
                                name: "Volume"
                                word: Audio.available && Audio.muted ? "Muted" : ""
                                value: Audio.volume
                                high: Audio.muted ? 100 : Audio.loud
                                step: Audio.step
                                enabled: Audio.available && !root.editing
                                onMoved: to => Audio.setVolume(to)
                            }
                        }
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
