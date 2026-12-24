import QtQuick
import qs

// The field that typing on the Mod panel lands in. Its first letter opens the launcher.
// Until the launcher is there it says what is typed (Shared.typed); from then on each
// key goes straight to the launcher's own field (Shared.heir), as if that had the
// keyboard: letters, enter, arrows, ctrl. Whoever holds it keeps the keyboard while
// Shared.handing is true, and lets go when that ends.
//
// Why not hand the keyboard over at once: Qt takes a window as focused only some
// time after niri does, and drops the keys that come between the two.
TextInput {
    id: root

    required property string name // of the panel, in Shared
    // The launcher is drawn in this same window, with this field as its own: the text stays
    // here, and the keyboard goes nowhere.
    property bool stays: false
    property string sent

    focus: true
    Keys.forwardTo: Shared.heir && !stays ? [Shared.heir] : []
    Keys.onPressed: event => {
        Shared.struck();
        event.accepted = false;
    }
    property bool ahead: false // it is Catcher's, and Tab is for the panel
    Keys.onTabPressed: event => { event.accepted = ahead; if (ahead && Shared.open === name) Shared.reached(1); }
    Keys.onBacktabPressed: event => { event.accepted = ahead; if (ahead && Shared.open === name) Shared.reached(-1); }
    Keys.onEscapePressed: Shared.hide(Shared.open)

    function start(): void {
        sent = "";
        clear();
    }
    // accents made of two keys arrive as text and not as keys, so the text is what counts
    onTextChanged: {
        if (text === sent)
            return;
        const first = Shared.open === name;
        if (!first && Shared.open !== "launcher" || first && text.trim() === "") {
            start(); // closed meanwhile, or only a space
            return;
        }
        let same = 0;
        while (same < sent.length && sent[same] === text[same])
            same++;
        const erased = sent.length - same;
        sent = text;
        Shared.struck();
        if (stays) {
            if (first)
                Shared.show("launcher", "");
            return;
        }
        if (first) {
            Shared.drawn = false;
            Shared.handing = true;
            Shared.typed(-1, "");
            Shared.show("launcher", "");
        }
        Shared.typed(erased, text.slice(same));
    }
}
