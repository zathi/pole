import QtQuick

// When a value is checked: on leaving the field, never while typing the first
// time. Once it has said something it listens as you fix it, and goes quiet the
// moment you are right.
QtObject {
    id: root

    property var rule: null // text => how to fix it, or ""
    property string problem
    property bool spoken: false
    property bool edited: false

    // Save calls this on every field
    function run(text: string): bool {
        problem = rule ? rule(text) : "";
        spoken = spoken || problem !== "";
        return problem === "";
    }

    function typed(text: string): void {
        edited = true;
        if (spoken)
            run(text);
    }

    function left(text: string): void {
        if (edited)
            run(text);
    }
}
