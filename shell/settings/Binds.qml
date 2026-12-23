pragma Singleton

import QtQuick
import Quickshell
import qs.settings

// What Pole does when asked, the key suggested for it, and how niri writes keys.
// Pole sets no key by itself.
Singleton {
    id: root

    readonly property var all: [
        ["Launcher", ["launcher", "toggle"], "Mod+Space"],
        ["Clipboard", ["clipboard", "toggle"], "Mod+Shift+V"],
        ["Quick settings", ["panels", "toggle", "quick settings"], "Mod+A"],
        ["Notifications", ["panels", "toggle", "notifications"], "Mod+N"],
        ["Calendar", ["panels", "toggle", "calendar"], "Mod+Shift+N"],
        ["Island", ["island", "open", "space"], "Mod+I"],
        ["Music", ["music", "open"], "Mod+Shift+M"],
        ["Settings", ["settings", "open"], "Mod+Comma"],
        ["Lock", ["lock"], "Mod+Alt+L"],
        ["Screenshot", ["screenshot"], "Print"],
        ["Record the screen", ["screenshot", "record"], "Shift+Print"],
        ["Volume up", ["volume", "up"], "XF86AudioRaiseVolume", true],
        ["Volume down", ["volume", "down"], "XF86AudioLowerVolume", true],
        ["Mute", ["volume", "mute"], "XF86AudioMute", true],
        ["Brightness up", ["brightness", "up"], "XF86MonBrightnessUp", true],
        ["Brightness down", ["brightness", "down"], "XF86MonBrightnessDown", true]
    ].map(([title, args, key, locked]) => ({ title, args, id: args.join(" "), key, locked: locked ?? false })) // locked: works on the lock too

    // one form for a key, however it is written: Shift+super+a is mod+shift+a
    function same(key: string): string {
        const parts = key.toLowerCase().split("+");
        const last = parts.pop();
        const names = { "super": "mod", "win": "mod", "control": "ctrl" };
        return [...parts.map(p => names[p] ?? p).sort(), last].join("+");
    }

    // the call in a bind, as an id above, or ""
    function call(bind: var): string {
        const spawn = bind.children.find(n => n.name === "spawn" || n.name === "spawn-sh");
        if (!spawn)
            return "";
        const words = spawn.name === "spawn" ? spawn.args.map(String)
            : (String(spawn.args[0]).match(/"[^"]*"|'[^']*'|\S+/g) ?? []).map(w => w.replace(/^["']|["']$/g, ""));
        const at = words.findIndex(w => w === "pole" || w.endsWith("/pole"));
        if (at < 0 || !["call", "ipc"].includes(words[at + 1]))
            return "";
        const args = words.slice(at + 2);
        const id = args.join(" ");
        const short_ = { "lock run": "lock", "screenshot run": "screenshot", "island open": "island open space" };
        return short_[id] ?? id;
    }
    // the bind that already makes this call, or null
    function of(id: string): var {
        return NiriFile.bound.find(b => call(b) === id) ?? null;
    }
    // what else this key does: in niri, or among what was picked here. "" is nothing
    function taken(key: string, id: string): string {
        const other = all.find(a => a.id !== id && NiriFile.binds[a.id] && same(NiriFile.binds[a.id]) === same(key));
        if (other)
            return other.title;
        const bind = NiriFile.bound.find(b => same(b.name) === same(key) && call(b) !== id);
        if (!bind)
            return "";
        const pole = all.find(a => a.id === call(bind));
        // its key was changed here, so it is free
        if (pole && NiriFile.binds[pole.id])
            return "";
        const act = bind.children[0];
        return pole ? pole.title : !act ? "nothing" : act.name.startsWith("spawn")
            ? String(act.args[0]).split(" ")[0].split("/").pop().replace(/^[a-z0-9]{32}-/, "") : act.name.replace(/-/g, " ");
    }

    // a key as its keycaps say it
    readonly property var caps: ({
        "super": "Mod", "return": "↵", "escape": "Esc", "comma": ",", "period": ".", "slash": "/", "minus": "-", "equal": "=",
        "semicolon": ";", "apostrophe": "'", "grave": "`", "backslash": "\\", "bracketleft": "[", "bracketright": "]",
        "left": "←", "right": "→", "up": "↑", "down": "↓", "page_up": "Page up", "page_down": "Page down",
        "xf86audioraisevolume": "Volume up", "xf86audiolowervolume": "Volume down", "xf86audiomute": "Mute",
        "xf86audiomicmute": "Mute mic", "xf86audioplay": "Play", "xf86audionext": "Next", "xf86audioprev": "Previous",
        "xf86audiostop": "Stop", "xf86monbrightnessup": "Brightness up", "xf86monbrightnessdown": "Brightness down"
    })
    function show(key: string): var {
        return key.split("+").map(k => caps[k.toLowerCase()] ?? Pages.capital(k.toLowerCase()));
    }

    // --- a key press, as niri writes it

    readonly property var modifiers: [Qt.Key_Shift, Qt.Key_Control, Qt.Key_Alt, Qt.Key_Meta, Qt.Key_Super_L, Qt.Key_Super_R,
        Qt.Key_AltGr, Qt.Key_CapsLock, Qt.Key_NumLock, Qt.Key_Hyper_L, Qt.Key_Hyper_R]
    readonly property var names: ({
        [Qt.Key_Space]: "Space", [Qt.Key_Return]: "Return", [Qt.Key_Enter]: "KP_Enter", [Qt.Key_Tab]: "Tab", [Qt.Key_Backtab]: "Tab",
        [Qt.Key_Escape]: "Escape", [Qt.Key_Backspace]: "BackSpace", [Qt.Key_Delete]: "Delete", [Qt.Key_Insert]: "Insert",
        [Qt.Key_Home]: "Home", [Qt.Key_End]: "End", [Qt.Key_PageUp]: "Page_Up", [Qt.Key_PageDown]: "Page_Down",
        [Qt.Key_Left]: "Left", [Qt.Key_Right]: "Right", [Qt.Key_Up]: "Up", [Qt.Key_Down]: "Down",
        [Qt.Key_Print]: "Print", [Qt.Key_Pause]: "Pause", [Qt.Key_Menu]: "Menu",
        [Qt.Key_Comma]: "Comma", [Qt.Key_Less]: "Comma", [Qt.Key_Period]: "Period", [Qt.Key_Greater]: "Period",
        [Qt.Key_Slash]: "Slash", [Qt.Key_Question]: "Slash", [Qt.Key_Semicolon]: "Semicolon", [Qt.Key_Colon]: "Semicolon",
        [Qt.Key_Apostrophe]: "Apostrophe", [Qt.Key_QuoteDbl]: "Apostrophe", [Qt.Key_Minus]: "Minus", [Qt.Key_Underscore]: "Minus",
        [Qt.Key_Equal]: "Equal", [Qt.Key_Plus]: "Equal", [Qt.Key_QuoteLeft]: "Grave", [Qt.Key_AsciiTilde]: "Grave",
        [Qt.Key_Backslash]: "Backslash", [Qt.Key_Bar]: "Backslash", [Qt.Key_BracketLeft]: "BracketLeft",
        [Qt.Key_BraceLeft]: "BracketLeft", [Qt.Key_BracketRight]: "BracketRight", [Qt.Key_BraceRight]: "BracketRight",
        [Qt.Key_VolumeUp]: "XF86AudioRaiseVolume", [Qt.Key_VolumeDown]: "XF86AudioLowerVolume", [Qt.Key_VolumeMute]: "XF86AudioMute",
        [Qt.Key_MicMute]: "XF86AudioMicMute", [Qt.Key_MediaPlay]: "XF86AudioPlay", [Qt.Key_MediaTogglePlayPause]: "XF86AudioPlay",
        [Qt.Key_MediaNext]: "XF86AudioNext", [Qt.Key_MediaPrevious]: "XF86AudioPrev", [Qt.Key_MediaStop]: "XF86AudioStop",
        [Qt.Key_MonBrightnessUp]: "XF86MonBrightnessUp", [Qt.Key_MonBrightnessDown]: "XF86MonBrightnessDown"
    })
    function held(modifiers: int): var {
        return [[Qt.MetaModifier, "Mod"], [Qt.ControlModifier, "Ctrl"], [Qt.AltModifier, "Alt"], [Qt.ShiftModifier, "Shift"]]
            .filter(([bit]) => modifiers & bit).map(([, name]) => name);
    }
    // "" when it is only a modifier, or a key with no name here
    function written(event: var): string {
        if (modifiers.includes(event.key))
            return "";
        const code = event.nativeScanCode; // Shift+1 arrives as "!", so digits go by their place
        const last = names[event.key]
            ?? (code >= 10 && code <= 19 && !(event.modifiers & Qt.KeypadModifier) ? String((code - 9) % 10)
            : event.key >= Qt.Key_0 && event.key <= Qt.Key_9 ? (event.modifiers & Qt.KeypadModifier ? "KP_" : "") + String.fromCharCode(event.key)
            : event.key >= Qt.Key_A && event.key <= Qt.Key_Z ? String.fromCharCode(event.key)
            : event.key >= Qt.Key_F1 && event.key <= Qt.Key_F35 ? "F" + (event.key - Qt.Key_F1 + 1) : "");
        return last === "" ? "" : [...held(event.modifiers), last].join("+");
    }
    // a letter alone would stop you typing it
    function usable(key: string): bool {
        const parts = key.split("+");
        return parts.some(p => ["Mod", "Ctrl", "Alt"].includes(p)) || /^(F\d+|Print|Pause|Menu|XF86.*)$/.test(parts[parts.length - 1]);
    }
}
