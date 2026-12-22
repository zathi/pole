pragma Singleton

import Quickshell

// The events of a day, for the calendar panel. The reader of the calendar files
// is the island's; until it is a service this has none.
Singleton {
    readonly property bool available: false
    readonly property string why: "no calendar"

    // { start, end, title, kind: "invite", "important", "focus" or "", allDay, unsure }, in order
    function on(day: date): var {
        return [];
    }
}
