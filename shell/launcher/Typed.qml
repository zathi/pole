pragma Singleton

import Quickshell

// What was typed in the launcher and not used: it is there the next time.
Singleton {
    property string text
    property int cursor

    function keep(what: string, at: int): void {
        text = what;
        cursor = at;
    }
}
