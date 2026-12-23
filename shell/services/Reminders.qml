pragma Singleton

import QtQuick
import Quickshell
import qs.config
import qs.services

// Says that an event of yours is about to start, once. Who shows it listens to due.
Singleton {
    id: root

    readonly property int before: Config.now.remindBefore // minutes; 0 is never

    signal due(string text)

    function look(): void {
        if (before === 0)
            return;
        const now = Agenda.now;
        const key = e => `${e.start.getTime()} ${e.title}`;
        // also the first minutes of tomorrow; the ones on now are not news
        const near = Agenda.between(now, new Date(now.getTime() + before * 60000 + 1))
            .filter(e => !e.allDay && !e.unsure && e.start > now);
        const fresh = near.filter(e => !kept.told.includes(key(e)));
        kept.told = near.map(key); // what has started is not asked about again
        if (fresh.length === 0)
            return;
        const what = fresh.length > 1 ? `${fresh.length} events` : Privacy.hides("calendar") || !fresh[0].title ? "An event" : fresh[0].title;
        due(`${what} in ${Math.round((fresh[0].start - now) / 60000)} min`);
    }

    onBeforeChanged: look()
    Connections {
        target: Agenda
        function onNowChanged(): void { root.look(); }
        function onEventsChanged(): void { root.look(); }
    }
    PersistentProperties {
        id: kept
        property list<string> told
        reloadableId: "reminders"
    }
}
