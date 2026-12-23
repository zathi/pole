import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.panels

// Every notification still waiting: today, then earlier, folded by app once
// there are more than two. A folded app opens, and folds again.
Panel {
    id: root

    property real most: 0 // the height there is
    property var unfolded: ({}) // by day and app
    property var torn: [] // the notes on their way out

    // what the list shows, top to bottom: a day, a note, a folded app, or the row
    // that folds an open one
    readonly property var rows: {
        const out = [];
        const notes = [...Notifications.list].sort((a, b) => root.at(b) - root.at(a) || b.id - a.id);
        for (const day of ["Today", "Earlier"]) {
            const here = notes.filter(n => Dates.same(root.at(n), clock.date) === (day === "Today"));
            if (here.length === 0)
                continue;
            out.push({ day });
            const seen = {};
            for (const note of here) {
                const app = note.desktopEntry || note.appName;
                if (seen[app])
                    continue;
                seen[app] = true;
                const all = here.filter(n => (n.desktopEntry || n.appName) === app);
                const key = `${day} ${app}`;
                if (all.length > Spec.stack && !root.unfolded[key]) {
                    out.push({ note, key, more: all.length });
                    continue;
                }
                if (all.length > Spec.stack)
                    out.push({ open: note.appName, key, more: all.length });
                out.push(...all.map(note => ({ note, key: "", more: 0 })));
            }
        }
        return out.map(same);
    }
    readonly property var cards: rows.filter(r => !r.day)

    // a row that did not change stays the same object, so what is drawn for it stays too
    readonly property var known: new Map()
    function same(row: var): var {
        const id = [row.day, row.open, row.note?.id, row.key, row.more].join("\n");
        if (known.get(id)?.note !== row.note || !known.has(id))
            known.set(id, row);
        return known.get(id);
    }

    function at(note: var): date {
        return Notifications.times[note.id] ?? new Date();
    }
    function when(note: var): string {
        const d = at(note), minutes = Math.floor((clock.date - d) / 60000);
        return minutes < 1 ? "now" : minutes < 60 ? `${minutes} min`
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
        const app = n => n.desktopEntry || n.appName;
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
        if (torn.length === 0)
            film.reset();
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

    edge: Qt.RightEdge
    width: Spec.width
    height: Math.min(most, head.height + Livery.spaceControls + content.height + 2 * Livery.spacePanel)
    onOpenChanged: {
        if (!open)
            return finish(torn);
        unfolded = {};
        known.clear();
        list.forceActiveFocus();
    }
    Keys.onEscapePressed: Shared.hide("notifications")

    Behavior on height {
        enabled: root.shown === 1
        Morph {}
    }

    MouseArea { anchors.fill: parent } // clicks on it stay on it
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Item {
        id: head
        x: Livery.spacePanel
        y: Livery.spacePanel
        width: parent.width - 2 * x
        height: Livery.sizeHeightDense

        Label {
            anchors.verticalCenter: parent.verticalCenter
            type: Livery.typeTitlePointer
            text: "Notifications"
        }
        Button {
            anchors.right: parent.right
            size: Livery.sizeHeightDense
            text: "Clear all"
            id: clear
            enabled: root.cards.length > 0 && torn.length === 0
            onClicked: {
                list.forceActiveFocus(); // the button turns off, and would take esc with it
                film.pull();
                root.tear([...Notifications.list]);
            }
        }
    }

    // one tab stop: arrows go through the cards, del dismisses one
    Roving {
        id: list
        x: Livery.spacePanel
        y: head.y + head.height + Livery.spaceControls
        width: parent.width - 2 * x
        height: parent.height - y - Livery.spacePanel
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

        ScrollArea {
            id: scroll
            opacity: film.remains
            anchors.fill: parent
            // room for the focus ring, which is outside the card
            anchors.margins: -Livery.spaceIconLabel
            contentHeight: content.height + 2 * Livery.spaceIconLabel
            clip: true

            Column {
                id: content
                x: Livery.spaceIconLabel
                y: Livery.spaceIconLabel
                width: list.width
                spacing: Livery.spaceControls

                Item { // calm, with some air around it
                    width: parent.width
                    height: empty.height + 2 * Livery.spaceGroup
                    visible: root.cards.length === 0

                    EmptyState {
                        id: empty
                        anchors.centerIn: parent
                        text: Notifications.available ? "Simply lovely." : Notifications.why
                    }
                }
                Repeater {
                    model: ScriptModel { values: root.rows }

                    Loader {
                        id: row
                        required property var modelData
                        width: content.width
                        sourceComponent: modelData.day ? day : modelData.open !== undefined ? group : card

                        Component {
                            id: day
                            SmallLabel { text: row.modelData.day }
                        }
                        Component {
                            id: group
                            GroupHead {
                                name: row.modelData.open
                                count: row.modelData.more
                                focusItem: list
                                focused: list.ringed && root.cards[list.index] === row.modelData
                                onFocusedChanged: if (focused) scroll.show(this)
                                onClicked: root.use(row.modelData)
                            }
                        }
                        Component {
                            id: card
                            Note {
                                id: note
                                note: row.modelData.note
                                when: root.when(row.modelData.note)
                                more: row.modelData.more
                                torn: !film.pulled && root.torn.includes(row.modelData.note)
                                focusItem: list
                                focused: list.ringed && root.cards[list.index] === row.modelData
                                onFocusedChanged: if (focused) scroll.show(around)

                                Item { // the note and its focus ring
                                    id: around
                                    anchors.fill: parent
                                    anchors.margins: -Livery.spaceIconLabel
                                }
                                onClicked: root.use(row.modelData)
                                onDismissed: root.dismiss(row.modelData)
                            }
                        }
                    }
                }
            }
        }
        // over the whole list: clear all takes it off in one pull
        TearOff {
            id: film
            // from the first card, under the day
            y: Math.max(0, Livery.spaceControls + (content.children[1]?.height ?? 0) - scroll.contentY)
            width: parent.width
            height: Math.min(parent.height, content.height) - y
            radius: Livery.radiusControlL
            lifted: clear.hovered || clear.ringed
            visible: root.cards.length > 0
        }
    }
}
