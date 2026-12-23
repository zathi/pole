import QtQuick
import Quickshell
import qs
import qs.kit
import qs.kit as Kit
import qs.services
import qs.panels

// Every notification still waiting: today, then earlier, folded by app once
// there are more than two.
Panel {
    id: root

    property real most: 0 // the height there is
    property var unfolded: ({}) // by day and app

    // what the list shows, top to bottom: a day, a note, or a folded app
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
                if (all.length > Spec.stack && !root.unfolded[key])
                    out.push({ note, key, more: all.length });
                else
                    out.push(...all.map(note => ({ note, key: "", more: 0 })));
            }
        }
        return out;
    }
    readonly property var cards: rows.filter(r => r.note)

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
            unfolded = Object.assign({}, unfolded, { [row.key]: true });
            return;
        }
        const own = row.note.actions.find(a => a.identifier === "default");
        if (!own)
            return;
        own.invoke();
        Shared.hide("notifications");
    }
    function dismiss(row: var): void {
        if (row.more === 0)
            return row.note.dismiss();
        const app = n => n.desktopEntry || n.appName;
        const today = Dates.same(at(row.note), clock.date);
        for (const n of Notifications.list.filter(n => app(n) === app(row.note) && Dates.same(root.at(n), clock.date) === today))
            n.dismiss();
    }

    edge: Qt.RightEdge
    width: Spec.width
    height: Math.min(most, head.height + Livery.spaceControls + content.height + 2 * Livery.spacePanel)
    onOpenChanged: {
        if (!open)
            return;
        unfolded = {};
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
            enabled: root.cards.length > 0
            onClicked: Notifications.clear()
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
            if (key !== Qt.Key_Delete || !root.cards[index])
                return false;
            root.dismiss(root.cards[index]);
            return true;
        }

        ScrollArea {
            id: scroll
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
                        sourceComponent: modelData.day ? day : card

                        Component {
                            id: day
                            SmallLabel { text: row.modelData.day }
                        }
                        Component {
                            id: card
                            Note {
                                id: note
                                note: row.modelData.note
                                when: root.when(row.modelData.note)
                                more: row.modelData.more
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
    }
}
