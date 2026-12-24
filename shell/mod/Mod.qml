import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.center
import qs.stage
import qs.config
import qs.island as Island
import qs.kit
import qs.launcher as Launcher
import qs.mod
import qs.pills as Pills
import qs.services

// The panel that a tap of Mod opens and another closes. Off (Config, modPanel) until
// it has its look: what is here is what it stands on.
Scope {
    id: root

    readonly property string name: "mod"
    readonly property bool on: Config.now.modPanel

    // Where Mod is left alone: the lock, a question from the system, and a game with the
    // screen to itself. The helper does not run there, so the game has Super whole.
    readonly property var window: Niri.focusedWindow
    readonly property bool asked: Shared.guests.some(g => !["launcher", "clipboard"].includes(g.name))
        || /pinentry|gcr-prompter|polkit|soteria/i.test(window?.app_id ?? "")
    readonly property bool playing: Island.Options.game(window?.app_id ?? "")
        && Pills.Fullscreen.on(Niri.focusedWorkspace?.output ?? "")
    readonly property bool free: !Shared.locked && !asked && !playing

    onFreeChanged: if (!free) Shared.hide(name)
    onOnChanged: if (!on) Shared.hide(name)

    function toggle(): void {
        if (!on || !free)
            return;
        // what you started from here closes the same way
        if (Shared.open === "launcher")
            Shared.hide("launcher");
        else
            Shared.toggle(name);
    }

    // Only when it opens: not on the way back from the launcher, nor turned round while it
    // still closes
    property string before: ""
    Connections {
        target: Shared
        function onOpenChanged(): void {
            if (Shared.open === root.name && root.before !== "launcher" && !closing.running)
                Chimes.play("panel");
            if (root.before === root.name && Shared.open === "")
                closing.restart();
            root.before = Shared.open;
        }
    }
    Timer {
        id: closing
        interval: Motion.delay
    }

    Tap {
        id: tap
        on: root.on && root.free
        onTapped: root.toggle()
    }

    IpcHandler {
        target: "mod"

        function toggle(): void {
            root.toggle();
        }
        function status(): string {
            return !root.on ? "off" : !root.free ? "waits: locked, a question or a game"
                : tap.ready ? "ready" : "no Super: pole-mod does not run";
        }
    }

    Catcher {
        name: root.name
        on: root.on && root.free
    }
    Stage {
        name: root.name
        finder: Launcher.Options.tiles ? tiles : null
    }
    Component {
        id: tiles
        Launcher.TileLook {}
    }
    Corner {}
}
