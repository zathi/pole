import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.panels

// Every notification still waiting, in a column of tiles: how many, then one for each app,
// newest first, today and earlier. More than two of one app are folded; it opens, and
// folds again.
Sheet {
    id: root

    property real most: 0 // the height there is
    property var unfolded: ({}) // by day and app
    property var torn: [] // the notes on their way out
    property bool seen: false // it was open, and not only made
    property date since // when it was open before this
    readonly property int apps: new Set(Notifications.list.map(app)).size
    readonly property real goal: Math.min(most, head.height + (head.visible ? Spec.gap : 0) + content.height)

    function app(note: var): string {
        return note.desktopEntry || note.appName;
    }

    // A tile for each app and day, by key; "first" has the label of its day over it. A row is a note, a folded app, or
    // what folds an open one
    readonly property var tiles: {
        const out = {};
        const notes = [...Notifications.list].sort((a, b) => root.at(b) - root.at(a) || b.id - a.id);
        for (const day of ["today", "earlier"]) {
            const here = notes.filter(n => Dates.same(root.at(n), clock.date) === (day === "today"));
            for (const name of new Set(here.map(app))) {
                const all = here.filter(n => app(n) === name), key = `${day} ${name}`, many = all.length > Spec.stack;
                const rows = many && !root.unfolded[key] ? [{ note: all[0], key, more: all.length }]
                    : [...(many ? [{ open: all[0].appName, key, more: all.length }] : []), ...all.map(note => ({ note, key: "", more: 0 }))];
                out[key] = { first: all[0] === here[0] && day === "earlier", rows: rows.map(same),
                    same: all.every(n => n.summary === all[0].summary),
                    critical: all.some(n => n.urgency === NotificationUrgency.Critical) };
            }
        }
        return out;
    }
    readonly property var cards: [].concat(...Object.values(tiles).map(t => t.rows))

    // a row that did not change stays the same object, so what is drawn for it stays too
    readonly property var known: new Map()
    function same(row: var): var {
        const id = [row.open, row.note?.id, row.key, row.more].join("\n");
        if (known.get(id)?.note !== row.note || !known.has(id))
            known.set(id, row);
        return known.get(id);
    }

    function at(note: var): date {
        return Notifications.times[note.id] ?? new Date();
    }
    function when(note: var): string {
        const d = at(note), minutes = Math.floor((clock.date - d) / 60000);
        return minutes < 1 ? "Now" : minutes < 60 ? `${minutes} min`
            : Dates.same(d, clock.date) ? `${Math.floor(minutes / 60)} h` : `${d.getDate()} ${Dates.months[d.getMonth()].slice(0, 3)}`;
    }
    function use(row: var): void {
        if (row.more > 0) {
            unfolded = Object.assign({}, unfolded, { [row.key]: !row.open });
            return;
        }
        const own = row.note.actions.find(a => a.identifier === "default");
        if (!own)
            return;
        own.invoke();
        Shared.hide("notifications");
    }
    // it comes off first, and is dismissed when it is gone
    function dismiss(row: var): void {
        if (row.more === 0)
            return tear([row.note]);
        const today = Dates.same(at(row.note), clock.date);
        tear(Notifications.list.filter(n => app(n) === app(row.note) && Dates.same(root.at(n), clock.date) === today));
    }
    function tear(notes: var): void {
        torn = torn.concat(notes);
        gone.createObject(root, { notes });
    }
    function finish(notes: var): void {
        const now = notes.filter(n => torn.includes(n));
        torn = torn.filter(n => !notes.includes(n));
        for (const n of now.filter(n => Notifications.list.includes(n)))
            n.dismiss();
    }
    Component {
        id: gone

        Timer {
            property var notes
            interval: Motion.morph
            running: true
            onTriggered: { root.finish(notes); destroy(); }
        }
    }

    width: Spec.width
    height: goal
    onOpenChanged: {
        if (!open) {
            if (seen)
                Seen.last = new Date();
            seen = false;
            return finish(torn);
        }
        seen = true;
        since = Seen.last;
        unfolded = {};
        known.clear();
        list.forceActiveFocus();
    }
    Keys.onEscapePressed: Shared.hide("notifications")

    Behavior on height {
        enabled: root.shown === 1
        Morph {}
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    TileSurface {
        id: head
        width: parent.width
        height: visible ? count.height + 2 * Spec.notesHead : 0
        visible: root.cards.length > 0

        Label {
            id: count
            x: Spec.inset
            y: Spec.notesHead
            type: Livery.typeDisplayMPointer
            font.features: ({ tnum: 1 })
            text: Notifications.list.length
        }
        Column {
            x: count.x + count.width + Spec.noteText
            anchors.verticalCenter: parent.verticalCenter
            width: clear.x - Livery.spaceControls - x

            Label {
                width: parent.width
                elide: Text.ElideRight
                type: Livery.typeTitlePointer
                text: "Notifications"
            }
            Label {
                width: parent.width
                elide: Text.ElideRight
                color: Livery.textSecondary
                text: root.apps === 1 ? "1 app" : `${root.apps} apps, newest first`
            }
        }
        Button {
            id: clear
            anchors.right: parent.right
            anchors.rightMargin: Spec.inset
            anchors.verticalCenter: parent.verticalCenter
            text: "Clear all"
            enabled: root.cards.length > 0 && root.torn.length === 0
            onClicked: {
                list.forceActiveFocus(); // the button turns off, and would take esc with it
                root.tear([...Notifications.list]);
            }
        }
    }

    // one tab stop: arrows go through the rows, del dismisses one
    Roving {
        id: list
        y: head.visible ? head.height + Spec.gap : 0
        width: parent.width
        height: parent.height - y
        horizontal: false
        vertical: true
        wraps: false
        count: root.cards.length
        onCountChanged: index = Math.max(0, Math.min(index, count - 1))
        onPicked: i => root.use(root.cards[i])
        claim: key => {
            if (key !== Qt.Key_Delete)
                return false;
            // while one comes off, the next press is for the one after it
            const row = root.cards.slice(index).find(r => !root.torn.includes(r.note));
            if (row?.note)
                root.dismiss(row);
            return true;
        }

        Item { // wider than the list, so the shadows are not cut
            x: -Spec.margin
            y: -Spec.gap / 2
            width: parent.width + 2 * Spec.margin
            height: parent.height - y + Livery.spacePanel
            clip: scroll.interactive || root.height !== root.goal

            ScrollArea {
                id: scroll
                x: Spec.margin
                y: Spec.gap / 2
                width: list.width
                height: list.height
                contentHeight: content.height
                clip: false
                interactive: content.height > root.most - list.y // and not while the height moves

                Column {
                    id: content
                    width: parent.width
                    spacing: Spec.gap

                    TileSurface { // calm, with some air around it
                        width: parent.width
                        height: empty.height + 2 * Livery.spaceSection
                        visible: root.cards.length === 0

                        EmptyState {
                            id: empty
                            anchors.centerIn: parent
                            room: parent.width - 2 * Spec.inset
                            text: Notifications.available ? "Simply lovely." : Notifications.why
                        }
                    }
                    Repeater {
                        model: ScriptModel { values: Object.keys(root.tiles) }

                        Column {
                            id: part

                            required property string modelData
                            readonly property var tile: root.tiles[modelData] ?? { first: false, rows: [], same: false, critical: false }
                            readonly property var notes: tile.rows.filter(r => r.note)
                            readonly property bool folded: tile.rows.length === 1 && tile.rows[0].more > 0
                            // all of it goes at once
                            readonly property bool torn: notes.length > 0 && notes.every(r => root.torn.includes(r.note))
                            onTornChanged: torn ? film.pull() : film.reset()

                            width: content.width
                            spacing: Livery.spaceIconLabel

                            // on the tiles' own ground: a wallpaper can be any colour
                            TileSurface {
                                x: Spec.noteSide
                                width: earlier.width + 2 * Spec.noteAir
                                height: earlier.height + Spec.noteAir
                                radius: height / 2
                                visible: part.tile.first
                                opacity: film.remains

                                SmallLabel {
                                    id: earlier
                                    anchors.centerIn: parent
                                    text: "Earlier"
                                }
                            }
                            Item {
                                width: parent.width
                                height: ground.height + (part.folded ? Spec.stackEdge : 0)

                                TileSurface { // the edge of the ones under it
                                    x: Spec.stackInset
                                    y: parent.height - height
                                    width: parent.width - 2 * x
                                    height: 2 * radius
                                    color: Livery.bgGroup
                                    visible: part.folded
                                    opacity: film.remains
                                }
                                TileSurface {
                                    id: ground
                                    width: parent.width
                                    height: rows.height + 2 * Spec.noteTile
                                    opacity: film.remains

                                    Column {
                                        id: rows
                                        x: Spec.noteSide - Spec.noteAir
                                        y: Spec.noteTile
                                        width: parent.width - 2 * x

                                        Repeater {
                                            model: ScriptModel { values: part.tile.rows }

                                            Loader {
                                                id: row
                                                required property var modelData
                                                readonly property bool ringed: list.ringed && root.cards[list.index] === modelData
                                                onRingedChanged: if (ringed) scroll.show(this)
                                                width: rows.width
                                                sourceComponent: modelData.open !== undefined ? group : card

                                                Component {
                                                    id: group
                                                    GroupHead {
                                                        name: row.modelData.open
                                                        count: row.modelData.more
                                                        focusItem: list
                                                        focused: row.ringed
                                                        onClicked: root.use(row.modelData)
                                                    }
                                                }
                                                Component {
                                                    id: card
                                                    Note {
                                                        note: row.modelData.note
                                                        when: root.when(row.modelData.note)
                                                        fresh: root.at(row.modelData.note) > root.since
                                                        more: row.modelData.more
                                                        same: part.tile.same
                                                        critical: more > 0 ? part.tile.critical : note?.urgency === NotificationUrgency.Critical
                                                        torn: !part.torn && root.torn.includes(row.modelData.note)
                                                        interactive: !root.torn.includes(row.modelData.note)
                                                        focusItem: list
                                                        focused: row.ringed
                                                        onClicked: root.use(row.modelData)
                                                        onDismissed: root.dismiss(row.modelData)
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                                TearOff {
                                    id: film
                                    anchors.fill: ground
                                    radius: Livery.radiusCard
                                    lifted: clear.hovered || clear.ringed
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
