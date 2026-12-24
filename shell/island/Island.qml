import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.kit
import qs.pills as Pills
import qs.services
import qs.island

// The island: one on every screen, and the strip it keeps free at the top.
Scope {
    id: root

    // with nowhere to say it, Pole says nothing by itself, and leaves the notifications to
    // another program
    Binding { target: Notes; property: "on"; value: Options.speaks }
    Binding { target: Levels; property: "on"; value: Options.speaks }
    Binding {
        target: Chimes
        property: "playing"
        value: Quickshell.screens.some(s => Options.game(Niri.windows[Niri.on(s.name).find(w => w.is_active)?.active_window_id]?.app_id ?? "")
            && Pills.Fullscreen.on(s.name))
    }
    Binding { target: Listening; property: "on"; value: Options.on }
    Binding { target: Beside; property: "on"; value: Options.on }
    Binding { target: News; property: "on"; value: Options.speaks }

    Binding {
        target: Shared
        property: "resting"
        value: ({ width: Spec.restWidth, height: Spec.restHeight, radius: Spec.restRadius, top: Spec.top, ear: Spec.ear })
    }

    // the dock keeps its space by it
    Binding {
        target: Shared
        property: "floats"
        value: Options.shape === "island"
    }

    // what you opened comes first: moments wait until it closes
    Binding {
        target: Moments
        property: "held"
        value: Shared.open === "island" || Shared.guest !== null || Options.corner && Shared.open !== ""
    }

    Variants {
        model: Quickshell.screens
        IslandWindow { peeks: root.peeks; onAwayChanged: root.away = Object.assign({}, root.away, { [output]: away }) }
    }
    property int peeks: 0
    property var away: ({}) // by output: hidden to leave the top to a window

    Binding {
        target: Motion
        property: "forceReduced"
        value: true
        when: Options.followSaver && Power.profile === "power saver"
    }

    // Windows start below the top strip. The island itself is not in it: it
    // reaches a little further down.
    Variants {
        model: Options.on && (Options.reserves || !Options.returnsOver) ? Quickshell.screens : []

        PanelWindow {
            required property ShellScreen modelData
            readonly property bool holds: !Options.off.includes(modelData.name) && (Options.reserves || !(root.away[modelData.name] ?? false))

            Under {
                id: under
                output: modelData.name
                screenWidth: modelData.width
                screenHeight: modelData.height
                k: Math.min(modelData.width, modelData.height) / Spec.tall
            }

            screen: modelData
            anchors { top: true; left: true; right: true }
            implicitHeight: 1
            exclusiveZone: !holds ? 0 : under.reserve
            color: "transparent"
            mask: Region {}
            WlrLayershell.namespace: "pole-top"
            WlrLayershell.layer: WlrLayer.Bottom
        }
    }

    IpcHandler {
        target: "island"

        // shows a hidden island for a moment
        function peek(): void { root.peeks++; }

        // space, music or calendar; nothing is the one you chose. The page that is open closes.
        function open(page: string): string {
            const pages = ["space", "music", "calendar"];
            if (page !== "" && !pages.includes(page))
                return "the pages are " + pages.join(", ");
            const to = page || Moments.page();
            if (Shared.open === "island" && Shared.page.split("/")[0] === to)
                Shared.hide("island");
            else
                Shared.show("island", to);
            return "";
        }
    }
    IpcHandler {
        target: "music"

        function open(): void { Shared.show("island", "music"); }
    }

    // proposed: the design lists no call for the volume and brightness keys
    IpcHandler {
        target: "volume"

        function up(): void { Levels.volume(true, false); }
        function down(): void { Levels.volume(false, false); }
        function mute(): void { Levels.mute(); }
    }
    IpcHandler {
        target: "brightness"

        function up(): void { Levels.brightness(true, false); }
        function down(): void { Levels.brightness(false, false); }
    }
}
